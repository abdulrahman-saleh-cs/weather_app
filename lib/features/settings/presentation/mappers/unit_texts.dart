import 'package:weather_app/features/settings/domain/domain.dart';
import 'package:weather_app/l10n/app_localizations.dart';

/// The wind speed unit written in the app's language ("km/h", "كم/س").
extension WindSpeedUnitText on WindSpeedUnit {
  String localized(AppLocalizations l) => switch (this) {
    WindSpeedUnit.kmh => l.windUnitKmh,
    WindSpeedUnit.mph => l.windUnitMph,
  };
}
