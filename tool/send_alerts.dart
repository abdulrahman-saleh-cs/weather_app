// Sends weather-alert pushes. Runs every hour on GitHub Actions (see
// .github/workflows/send_alerts.yml). Run it by hand with:
//
//   FIREBASE_SERVICE_ACCOUNT='<the key json>' dart run tool/send_alerts.dart
//
// What it does, in order:
//  1. reads the registered phones from Firestore (token, language, cities);
//  2. gets each different city's forecast from Open-Meteo once;
//  3. builds the alerts with the SAME rules as the app (AlertEngine);
//  4. for each phone, sends the alerts that are worth a push and were not sent
//     yet, using Firebase Cloud Messaging;
//  5. writes down what it sent in the phone's Firestore record ("sent"), so the
//     next run does not send it again.
//
// The log is public (the repository is), so it only prints counts: never
// tokens, ids or city names.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/core/databases/api/end_points.dart';
import 'package:weather_app/features/alerts/data/models/models.dart';
import 'package:weather_app/features/alerts/domain/entities/entities.dart';
import 'package:weather_app/features/alerts/domain/rules/rules.dart';

import 'alert_words.dart';

// ---------------------------------------------------------------- settings
// Change these to change what gets pushed.

/// Only alerts of this level or higher are pushed ("Be careful" and up).
const _minSeverity = AlertSeverity.caution;

/// How early an alert is pushed before it starts.
const _leadCaution = Duration(hours: 12);
const _leadSevere = Duration(hours: 24);

/// Quiet hours, on the city's own clock. "Important" alerts ignore them. An
/// alert held back is not lost: it is pushed in the first run after the quiet
/// hours, when it is still relevant.
const _quietFromHour = 23;
const _quietToHour = 7;

/// Two alerts of the same kind in the same city closer than this are one alert
/// (the same rule the app uses for its notifications list).
const _sameAlertGap = Duration(hours: 3);

/// Most pushes one phone gets in one run; the rest wait for the next run.
const _maxPerPhone = 5;

/// A phone that has not opened the app for this long is forgotten.
const _forgetAfter = Duration(days: 120);

const _channelId = 'weather_alerts';
const _forecastHourly =
    'temperature_2m,weather_code,is_day,apparent_temperature,'
    'precipitation_probability,precipitation,rain,showers,snowfall,'
    'wind_speed_10m,wind_gusts_10m,uv_index,visibility,pressure_msl,cape';

// -------------------------------------------------------------------- main

Future<void> main() async {
  final raw = Platform.environment['FIREBASE_SERVICE_ACCOUNT'];
  if (raw == null || raw.trim().isEmpty) {
    stderr.writeln('FIREBASE_SERVICE_ACCOUNT is not set.');
    exit(1);
  }
  final key = jsonDecode(raw) as Map<String, dynamic>;
  final project = key['project_id'] as String;
  final auth = await clientViaServiceAccount(
    ServiceAccountCredentials.fromJson(key),
    ['https://www.googleapis.com/auth/cloud-platform'],
  );
  try {
    await _run(auth, project);
  } catch (error) {
    stderr.writeln('Run failed: ${error.runtimeType}');
    exitCode = 1;
  } finally {
    auth.close();
  }
}

Future<void> _run(AuthClient auth, String project) async {
  final store = _Firestore(auth, project);
  final now = DateTime.now().toUtc();

  // 1. Phones. Forget old ones and extra copies of the same token (a phone that
  // signed in again gets a new record).
  final all = await store.devices();
  all.sort(
    (a, b) => (b.updatedAt ?? DateTime.utc(1970)).compareTo(
      a.updatedAt ?? DateTime.utc(1970),
    ),
  );
  final seenTokens = <String>{};
  final phones = <_Phone>[];
  var forgotten = 0;
  for (final p in all) {
    final old =
        p.updatedAt != null && now.difference(p.updatedAt!) > _forgetAfter;
    if (p.token.isEmpty || old || !seenTokens.add(p.token)) {
      await store.delete(p.id);
      forgotten++;
      continue;
    }
    if (p.enabled && p.cities.isNotEmpty) phones.add(p);
  }

  // 2 + 3. One forecast per different city.
  final cities = <String, _City>{};
  for (final p in phones) {
    for (final c in p.cities) {
      cities.putIfAbsent(c.key, () => c);
    }
  }
  final web =
      http.Client(); // NOT the signed-in client: no key goes to a 3rd party
  final byCity = <String, _CityAlerts>{};
  var cityFailures = 0;
  final entries = cities.entries.toList();
  for (var i = 0; i < entries.length; i += 5) {
    final batch = entries.sublist(i, math.min(i + 5, entries.length));
    await Future.wait(
      batch.map((e) async {
        try {
          byCity[e.key] = await _loadCity(web, e.value);
        } catch (_) {
          cityFailures++;
        }
      }),
    );
  }
  web.close();

  // 4 + 5. Push.
  final words = <String, ArbStrings>{};
  var pushes = 0;
  var dead = 0;
  for (final phone in phones) {
    final language = phone.language == 'ar' ? 'ar' : 'en';
    final w = words.putIfAbsent(language, () => ArbStrings.load(language));

    final due = <_Due>[];
    for (final city in phone.cities) {
      final data = byCity[city.key];
      if (data == null) continue;
      for (final alert in data.alerts) {
        if (!_isDue(alert, data.now)) continue;
        final id = '${city.key}|${alert.type.name}';
        if (!_isNew(phone.sent[id], alert)) continue;
        due.add(_Due(city, alert, id, data.now));
      }
    }
    due.sort((a, b) {
      final bySeverity = b.alert.severity.index.compareTo(
        a.alert.severity.index,
      );
      return bySeverity != 0
          ? bySeverity
          : a.alert.start.compareTo(b.alert.start);
    });

    var changed = false;
    var gone = false;
    for (final d in due.take(_maxPerPhone)) {
      final text = alertTextFor(
        w,
        d.alert,
        tempUnit: phone.temperatureUnit,
        windUnit: phone.windUnit,
      );
      final when = alertWhen(w, d.alert, d.cityNow);
      final place = d.city.label.isNotEmpty ? d.city.label : d.city.name;
      final result = await _send(
        auth,
        project,
        token: phone.token,
        title: text.title,
        body: '$place · $when\n${text.detail} ${text.tip}',
        tag: _tag(d.id),
      );
      if (result == _Result.sent) {
        phone.sent[d.id] = {
          's': d.alert.start.millisecondsSinceEpoch,
          'e': d.alert.end.millisecondsSinceEpoch,
          'v': d.alert.severity.index,
          'at': now.millisecondsSinceEpoch,
        };
        changed = true;
        pushes++;
      } else if (result == _Result.deadToken) {
        await store.delete(phone.id);
        dead++;
        gone = true;
        break;
      }
    }
    if (gone) continue;

    // Forget what was sent long ago (the alert is over).
    final cutoff = now
        .subtract(const Duration(hours: 48))
        .millisecondsSinceEpoch;
    final before = phone.sent.length;
    phone.sent.removeWhere(
      (_, v) => v is Map && (v['e'] as int? ?? 0) < cutoff,
    );
    if (changed || phone.sent.length != before) await store.saveSent(phone);
  }

  stdout.writeln(
    'Phones: ${phones.length}, cities: ${cities.length} '
    '(failed: $cityFailures), pushes sent: $pushes, '
    'removed: ${forgotten + dead}.',
  );
}

// ------------------------------------------------------------------ alerts

class _CityAlerts {
  _CityAlerts(this.now, this.alerts);
  final DateTime now;
  final List<AlertEntity> alerts;
}

Future<_CityAlerts> _loadCity(http.Client web, _City city) async {
  Future<Map<String, dynamic>> get(
    String base,
    String path,
    String hourly,
  ) async {
    final uri = Uri.parse('$base$path').replace(
      queryParameters: {
        ApiKeys.lat: '${city.lat}',
        ApiKeys.lon: '${city.lon}',
        ApiKeys.hourly: hourly,
        ApiKeys.timezone: 'auto',
        ApiKeys.forecastDays: '3',
      },
    );
    final res = await web.get(uri).timeout(const Duration(seconds: 30));
    if (res.statusCode != 200) throw HttpException('status ${res.statusCode}');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // Air quality and sea data only add extra alerts: no data is fine.
  Future<HourlySeries?> optional(
    String base,
    String path,
    String hourly,
  ) async {
    try {
      final block = (await get(base, path, hourly))['hourly'];
      return block is Map<String, dynamic>
          ? HourlySeriesModel.fromJson(block)
          : null;
    } catch (_) {
      return null;
    }
  }

  final airFuture = optional(
    EndPoints.airQualityBaseUrl,
    EndPoints.airQuality,
    'dust,us_aqi',
  );
  final marineFuture = optional(
    EndPoints.marineBaseUrl,
    EndPoints.marine,
    'wave_height',
  );
  final forecast = await get(
    EndPoints.forecastBaseUrl,
    EndPoints.forecast,
    _forecastHourly,
  );
  final sources = AlertSourcesModel.fromJson(
    forecast,
    air: await airFuture,
    marine: await marineFuture,
  );
  return _CityAlerts(
    sources.now,
    AlertEngine.build(
      now: sources.now,
      forecast: sources.forecast,
      air: sources.air,
      marine: sources.marine,
    ),
  );
}

class _Due {
  _Due(this.city, this.alert, this.id, this.cityNow);
  final _City city;
  final AlertEntity alert;
  final String id;
  final DateTime cityNow;
}

/// Worth a push now? (Level, how soon it starts, quiet hours.)
bool _isDue(AlertEntity alert, DateTime cityNow) {
  if (alert.severity.index < _minSeverity.index) return false;
  if (!alert.end.isAfter(cityNow)) return false;
  final severe = alert.severity == AlertSeverity.severe;
  final lead = severe ? _leadSevere : _leadCaution;
  if (alert.start.isAfter(cityNow.add(lead))) return false;
  if (!severe && _isQuiet(cityNow)) return false;
  return true;
}

bool _isQuiet(DateTime cityNow) {
  final h = cityNow.hour;
  return _quietFromHour > _quietToHour
      ? h >= _quietFromHour || h < _quietToHour
      : h >= _quietFromHour && h < _quietToHour;
}

/// Not sent yet? The same alert (same kind and city, overlapping or less than
/// [_sameAlertGap] apart) is not sent again, unless it got worse.
bool _isNew(Object? recorded, AlertEntity alert) {
  if (recorded is! Map) return true;
  final s = recorded['s'];
  final e = recorded['e'];
  final v = recorded['v'];
  if (s is! int || e is! int) return true;
  final sentStart = DateTime.fromMillisecondsSinceEpoch(s, isUtc: true);
  final sentEnd = DateTime.fromMillisecondsSinceEpoch(e, isUtc: true);
  final sameAlert =
      !alert.start.isAfter(sentEnd.add(_sameAlertGap)) &&
      !sentStart.isAfter(alert.end.add(_sameAlertGap));
  if (!sameAlert) return true;
  return v is int && alert.severity.index > v;
}

/// A pushed alert of the same kind and city REPLACES the one already on the
/// phone's screen instead of stacking up.
String _tag(String id) => id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');

// --------------------------------------------------------------------- FCM

enum _Result { sent, deadToken, failed }

Future<_Result> _send(
  http.Client auth,
  String project, {
  required String token,
  required String title,
  required String body,
  required String tag,
}) async {
  try {
    final res = await auth.post(
      Uri.parse(
        'https://fcm.googleapis.com/v1/projects/$project/messages:send',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'message': {
          'token': token,
          'notification': {'title': title, 'body': body},
          'data': {'route': 'notifications'},
          'android': {
            'priority': 'HIGH',
            'ttl': '21600s',
            'collapse_key': tag,
            'notification': {'channel_id': _channelId, 'tag': tag},
          },
        },
      }),
    );
    if (res.statusCode == 200) return _Result.sent;
    // The phone uninstalled the app (or the token is old): forget it.
    if (res.statusCode == 404 || res.body.contains('UNREGISTERED')) {
      return _Result.deadToken;
    }
    stderr.writeln('FCM answered ${res.statusCode}.');
    return _Result.failed;
  } catch (_) {
    return _Result.failed;
  }
}

// --------------------------------------------------------------- Firestore

class _City {
  _City(this.name, this.label, this.lat, this.lon);
  final String name;
  final String label;
  final double lat;
  final double lon;

  /// The same place gets the same key on every phone.
  String get key => '${lat.toStringAsFixed(2)}_${lon.toStringAsFixed(2)}';
}

class _Phone {
  _Phone({
    required this.id,
    required this.token,
    required this.language,
    required this.temperatureUnit,
    required this.windUnit,
    required this.enabled,
    required this.updatedAt,
    required this.cities,
    required this.sent,
  });

  factory _Phone.fromDocument(Map<String, dynamic> doc) {
    final fields = (doc['fields'] as Map<String, dynamic>?) ?? const {};
    dynamic read(String name) {
      final v = fields[name];
      return v is Map<String, dynamic> ? _decode(v) : null;
    }

    final cities = <_City>[];
    final list = read('cities');
    if (list is List) {
      for (final c in list) {
        if (c is! Map) continue;
        final lat = c['lat'];
        final lon = c['lon'];
        if (lat is! num || lon is! num) continue;
        cities.add(
          _City(
            '${c['name'] ?? ''}',
            '${c['label'] ?? ''}',
            lat.toDouble(),
            lon.toDouble(),
          ),
        );
      }
    }
    final sent = read('sent');
    return _Phone(
      id: (doc['name'] as String).split('/').last,
      token: read('token') is String ? read('token') as String : '',
      language: read('language') is String ? read('language') as String : 'en',
      // Phones registered before units were saved get °C and km/h.
      temperatureUnit:
          TemperatureUnit.values.asNameMap()[read('temperatureUnit')] ??
          TemperatureUnit.celsius,
      windUnit:
          WindSpeedUnit.values.asNameMap()[read('windUnit')] ??
          WindSpeedUnit.kmh,
      enabled: read('enabled') == true,
      updatedAt: read('updatedAt') is DateTime
          ? read('updatedAt') as DateTime
          : null,
      cities: cities,
      sent: sent is Map ? Map<String, dynamic>.from(sent) : <String, dynamic>{},
    );
  }

  final String id;
  final String token;
  final String language;
  final TemperatureUnit temperatureUnit;
  final WindSpeedUnit windUnit;
  final bool enabled;
  final DateTime? updatedAt;
  final List<_City> cities;

  /// What was already pushed to this phone: alert id -> {s, e, v, at}.
  final Map<String, dynamic> sent;
}

class _Firestore {
  _Firestore(this._http, this._project);

  final http.Client _http;
  final String _project;

  String get _base =>
      'https://firestore.googleapis.com/v1/projects/$_project/databases/(default)/documents';

  Future<List<_Phone>> devices() async {
    final out = <_Phone>[];
    String? pageToken;
    do {
      final uri = Uri.parse(
        '$_base/devices',
      ).replace(queryParameters: {'pageSize': '300', 'pageToken': ?pageToken});
      final res = await _http.get(uri);
      if (res.statusCode != 200) {
        throw HttpException('Firestore list failed: ${res.statusCode}');
      }
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      for (final doc in (body['documents'] as List? ?? const [])) {
        out.add(_Phone.fromDocument(doc as Map<String, dynamic>));
      }
      pageToken = body['nextPageToken'] as String?;
    } while (pageToken != null);
    return out;
  }

  Future<void> saveSent(_Phone phone) async {
    final uri = Uri.parse('$_base/devices/${phone.id}')
        .replace(queryParameters: {'updateMask.fieldPaths': 'sent'});
    final res = await _http.patch(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fields': {'sent': _encode(phone.sent)},
      }),
    );
    if (res.statusCode != 200) {
      stderr.writeln('Save failed: ${res.statusCode}.');
    }
  }

  Future<void> delete(String id) async {
    final res = await _http.delete(Uri.parse('$_base/devices/$id'));
    if (res.statusCode != 200) {
      stderr.writeln('Delete failed: ${res.statusCode}.');
    }
  }
}

dynamic _decode(Map<String, dynamic> v) {
  if (v.containsKey('stringValue')) return v['stringValue'];
  if (v.containsKey('booleanValue')) return v['booleanValue'];
  if (v.containsKey('integerValue')) return int.parse('${v['integerValue']}');
  if (v.containsKey('doubleValue')) return (v['doubleValue'] as num).toDouble();
  if (v.containsKey('timestampValue')) {
    return DateTime.parse(v['timestampValue'] as String).toUtc();
  }
  if (v.containsKey('arrayValue')) {
    final values = (v['arrayValue'] as Map)['values'] as List? ?? const [];
    return [for (final e in values) _decode(e as Map<String, dynamic>)];
  }
  if (v.containsKey('mapValue')) {
    final fields = (v['mapValue'] as Map)['fields'] as Map? ?? const {};
    return {
      for (final e in fields.entries)
        e.key as String: _decode(e.value as Map<String, dynamic>),
    };
  }
  return null;
}

Map<String, dynamic> _encode(dynamic v) {
  if (v == null) return {'nullValue': null};
  if (v is bool) return {'booleanValue': v};
  if (v is int) return {'integerValue': '$v'};
  if (v is double) return {'doubleValue': v};
  if (v is String) return {'stringValue': v};
  if (v is List) {
    return {
      'arrayValue': {
        'values': [for (final e in v) _encode(e)],
      },
    };
  }
  if (v is Map) {
    return {
      'mapValue': {
        'fields': {for (final e in v.entries) '${e.key}': _encode(e.value)},
      },
    };
  }
  return {'stringValue': '$v'};
}
