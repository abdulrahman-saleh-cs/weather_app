import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:weather_app/core/errors/failure.dart';
import 'package:weather_app/l10n/app_localizations.dart';

export 'package:weather_app/l10n/app_localizations.dart';

/// Short access to the translations: `context.l10n.settings`.
extension AppL10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// `true` while the app is in Arabic.
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
}

/// Tells the data layer which language the user picked (for example to ask
/// for city names in Arabic). The language is read when needed, so a change in
/// the settings is used by the next request.
class LanguageCodeProvider {
  LanguageCodeProvider(this._read);

  final String Function() _read;

  String get code => _read();
}

/// Arabic letters must not be spread apart: letter spacing breaks the
/// joining of the letters. Texts that use letter spacing (small uppercase
/// labels) call this so that Arabic gets none.
extension ArabicSafeTextStyle on TextStyle {
  TextStyle arabicSafe(BuildContext context) =>
      context.isArabic ? copyWith(letterSpacing: 0) : this;
}

/// Replaces Arabic-Indic digits (٠١٢…) with Western ones (012…), so numbers
/// look the same in both languages.
String westernDigits(String text) {
  const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final out = StringBuffer();
  for (final char in text.split('')) {
    var digit = arabicIndic.indexOf(char);
    if (digit < 0) digit = persian.indexOf(char);
    out.write(digit < 0 ? char : '$digit');
  }
  return out.toString();
}

/// Removes the Arabic vowel marks (tashkeel: U+064B to U+0652, and U+0670).
/// The place services write some names with them and others without, so place
/// names are shown without. Letters such as أ إ آ stay as they are.
///
/// Only for showing and comparing: a saved name is a key and is never changed.
String withoutTashkeel(String text) => text.replaceAll(_tashkeel, '');

final _tashkeel = RegExp(r'[\u064B-\u0652\u0670]');

/// A date in the app's language (month and day names), with Western digits.
String formatDate(BuildContext context, String pattern, DateTime date) {
  final locale = Localizations.localeOf(context).toString();
  return westernDigits(DateFormat(pattern, locale).format(date));
}

/// The translated message for a failure. [message] is only used for an answer
/// of the server: its texts are English only, so Arabic shows a general one.
String localizedError(
  AppLocalizations l,
  FailureType type,
  String message,
) => switch (type) {
  FailureType.noInternet => l.errorNoInternet,
  FailureType.timeout => l.errorTimeout,
  FailureType.server => l.localeName == 'ar' ? l.errorUnexpected : message,
  FailureType.unexpected => l.errorUnexpected,
};
