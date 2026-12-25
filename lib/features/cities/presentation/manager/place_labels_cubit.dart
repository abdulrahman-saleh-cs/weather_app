import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/core.dart';
import 'package:weather_app/features/cities/domain/domain.dart';
import 'country_names_ar.dart';
import 'place_labels_state.dart';

/// Finds the name of each saved place in the app's language, so a city saved as
/// "Benghazi" is shown as "بنغازي" in Arabic (and the other way round).
///
/// Cities keep the name they were saved with: that name is the key that the
/// saved cities, the alerts and the notifications use, so it never changes.
/// This cubit only adds the name to SHOW. Each answer is kept on the phone, so
/// a place is looked up once per language.
class PlaceLabelsCubit extends Cubit<PlaceLabelsState> {
  PlaceLabelsCubit({
    required SearchCities searchCities,
    required CacheHelper cache,
    required LanguageCodeProvider language,
    required Stream<String> languageChanges,
  }) : _searchCities = searchCities,
       _cache = cache,
       _language = language,
       super(const PlaceLabelsState()) {
    // A new language: show the saved answers at once, look up the missing ones.
    _languageSub = languageChanges.listen((_) => _resolve());
  }

  final SearchCities _searchCities;
  final CacheHelper _cache;
  final LanguageCodeProvider _language;
  StreamSubscription<String>? _languageSub;

  static const _cacheKey = 'place_labels';

  /// Farthest a search result may be from the saved place to be the same place.
  static const _sameCityKm = 60.0;

  /// Every place asked for in this session, by coordinates.
  final Map<String, PlaceRef> _known = {};
  Map<String, dynamic>? _store;

  /// Places with no name in a language, so they are not asked for again today.
  final Set<String> _missing = {};
  int _round = 0;

  /// Remembers these places and finds their names in the app's language.
  /// Never throws.
  Future<void> ensure(Iterable<PlaceRef> places) async {
    for (final p in places) {
      if (p.name.trim().length < 2) continue;
      _known[PlaceLabelsState.keyOf(p.latitude, p.longitude)] = p;
    }
    await _resolve();
  }

  Future<void> _resolve() async {
    try {
      final round = ++_round;
      final lang = _language.code;
      final places = _known.values.toList();

      // 1. What is already known: shown at once.
      _emitKnown(lang, places);

      // 2. The missing names, from the internet, one place at a time.
      for (final p in places) {
        if (isClosed || round != _round) return; // a newer request took over
        final key = _entryKey(p, lang);
        final saved = _data[key];
        if (saved is Map && _fits('${saved['n']}', lang)) {
          // Remembered by name too: notifications know only the name.
          _data[_nameKey(p.name, lang)] = saved;
          continue;
        }
        if (_missing.contains(key)) continue;
        final label = await _lookup(p);
        // An English answer must not be kept as the Arabic name.
        if (label == null || !_fits(label.name, lang)) {
          _missing.add(key);
          continue;
        }
        final entry = {'n': label.name, 's': label.subtitle};
        _data[key] = entry;
        _data[_nameKey(p.name, lang)] = entry;
        await _save();
        if (isClosed || round != _round) return;
        _emitKnown(lang, places);
      }
    } catch (_) {
      // A name is a nicety: the saved name is shown instead.
    }
  }

  /// The place as the search of the app's language writes it: the result with
  /// the same name that is nearest to the saved place.
  Future<PlaceLabel?> _lookup(PlaceRef place) async {
    final found = (await _searchCities(
      place.name,
    )).getOrElse(() => <CityEntity>[]);
    CityEntity? nearest;
    var best = double.infinity;
    for (final c in found) {
      final d = _distanceKm(
        c.latitude,
        c.longitude,
        place.latitude,
        place.longitude,
      );
      if (d < best) {
        best = d;
        nearest = c;
      }
    }
    if (nearest == null || best > _sameCityKm) return null;
    return PlaceLabel(name: nearest.name, subtitle: nearest.subtitle);
  }

  void _emitKnown(String lang, List<PlaceRef> places) {
    final byCoords = <String, PlaceLabel>{};
    final byName = <String, PlaceLabel>{};
    // Cities looked up before, also ones that are no longer saved.
    for (final e in _data.entries) {
      final value = e.value;
      if (!e.key.startsWith('name|$lang|') || value is! Map) continue;
      byName[e.key.substring('name|$lang|'.length)] = PlaceLabel(
        name: '${value['n']}',
        subtitle: '${value['s']}',
      );
    }
    for (final p in places) {
      final entry = _data[_entryKey(p, lang)];
      if (entry is! Map || !_fits('${entry['n']}', lang)) continue;
      final label = PlaceLabel(
        name: '${entry['n']}',
        subtitle: '${entry['s']}',
      );
      byCoords[PlaceLabelsState.keyOf(p.latitude, p.longitude)] = label;
      byName[p.name] = label;
    }
    emit(PlaceLabelsState(byCoords: byCoords, byName: byName));
  }

  static String _nameKey(String name, String lang) => 'name|$lang|$name';

  /// Whether [name] can be shown in [lang].
  static bool _fits(String name, String lang) =>
      lang != 'ar' || RegExp(r'[\u0621-\u064A]').hasMatch(name);

  static String _entryKey(PlaceRef p, String lang) =>
      '${p.latitude}|${p.longitude}|$lang';

  /// The answers kept on the phone (read once).
  Map<String, dynamic> get _data => _store ??= _read();

  Map<String, dynamic> _read() {
    try {
      final raw = _cache.getString(key: _cacheKey);
      if (raw == null) return {};
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  Future<void> _save() async {
    try {
      await _cache.saveData(key: _cacheKey, value: jsonEncode(_data));
    } catch (_) {
      // Not saved: it is looked up again next time.
    }
  }

  static double _distanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    double rad(double degrees) => degrees * math.pi / 180;
    final dLat = rad(lat2 - lat1);
    final dLon = rad(lon2 - lon1);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat1)) *
            math.cos(rad(lat2)) *
            math.pow(math.sin(dLon / 2), 2);
    return 2 * 6371.0 * math.asin(math.sqrt(a));
  }

  @override
  Future<void> close() {
    _languageSub?.cancel();
    return super.close();
  }
}

extension PlaceNameContext on BuildContext {
  /// The name of a place saved as [storedName], written in the app's language
  /// (the saved name itself until the other one is known). Use it inside
  /// `build`: the text updates by itself when the name arrives.
  String placeName(String storedName) =>
      countryName(
        watch<PlaceLabelsCubit>().state.nameOf(storedName),
        Localizations.localeOf(this).languageCode,
      );
}
