import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Daycast'**
  String get appName;

  /// No description provided for @refreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh. Check your internet connection.'**
  String get refreshFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @tomorrowInline.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get tomorrowInline;

  /// No description provided for @dayWordToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get dayWordToday;

  /// No description provided for @dayWordYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get dayWordYesterday;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @timeAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get timeAm;

  /// No description provided for @timePm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get timePm;

  /// No description provided for @weekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdaySun;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @cities.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get cities;

  /// No description provided for @forecast.
  ///
  /// In en, this message translates to:
  /// **'Forecast'**
  String get forecast;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errorNoInternet;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The connection timed out'**
  String get errorTimeout;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred'**
  String get errorUnexpected;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @currentCity.
  ///
  /// In en, this message translates to:
  /// **'Current city'**
  String get currentCity;

  /// No description provided for @nextForecast.
  ///
  /// In en, this message translates to:
  /// **'Next Forecast'**
  String get nextForecast;

  /// No description provided for @humidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// No description provided for @wind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get wind;

  /// No description provided for @rainChance.
  ///
  /// In en, this message translates to:
  /// **'Rain chance'**
  String get rainChance;

  /// No description provided for @snowChance.
  ///
  /// In en, this message translates to:
  /// **'Snow chance'**
  String get snowChance;

  /// No description provided for @sleetChance.
  ///
  /// In en, this message translates to:
  /// **'Sleet chance'**
  String get sleetChance;

  /// No description provided for @windUnitKmh.
  ///
  /// In en, this message translates to:
  /// **'km/h'**
  String get windUnitKmh;

  /// No description provided for @windUnitMph.
  ///
  /// In en, this message translates to:
  /// **'mph'**
  String get windUnitMph;

  /// No description provided for @conditionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear sky'**
  String get conditionClear;

  /// No description provided for @conditionPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get conditionPartlyCloudy;

  /// No description provided for @conditionCloudy.
  ///
  /// In en, this message translates to:
  /// **'Cloudy'**
  String get conditionCloudy;

  /// No description provided for @conditionFog.
  ///
  /// In en, this message translates to:
  /// **'Foggy'**
  String get conditionFog;

  /// No description provided for @conditionDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Light drizzle'**
  String get conditionDrizzle;

  /// No description provided for @conditionRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get conditionRain;

  /// No description provided for @conditionHeavyRain.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain'**
  String get conditionHeavyRain;

  /// No description provided for @conditionThunderstorm.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get conditionThunderstorm;

  /// No description provided for @conditionSnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get conditionSnow;

  /// No description provided for @conditionSleet.
  ///
  /// In en, this message translates to:
  /// **'Sleet'**
  String get conditionSleet;

  /// No description provided for @conditionHail.
  ///
  /// In en, this message translates to:
  /// **'Hail'**
  String get conditionHail;

  /// No description provided for @conditionWindy.
  ///
  /// In en, this message translates to:
  /// **'Windy'**
  String get conditionWindy;

  /// No description provided for @highLow.
  ///
  /// In en, this message translates to:
  /// **'H:{high}°  L:{low}°'**
  String highLow(String high, String low);

  /// No description provided for @alertsAllClear.
  ///
  /// In en, this message translates to:
  /// **'All clear'**
  String get alertsAllClear;

  /// No description provided for @alertsNoneFor.
  ///
  /// In en, this message translates to:
  /// **'No alerts for {city} in the next two days.'**
  String alertsNoneFor(String city);

  /// No description provided for @alertsPlanAround.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One thing to plan around in {city} over the next two days.} other{{count} things to plan around in {city} over the next two days.}}'**
  String alertsPlanAround(int count, String city);

  /// No description provided for @basedOnForecast.
  ///
  /// In en, this message translates to:
  /// **'Based on the forecast, not official warnings.'**
  String get basedOnForecast;

  /// No description provided for @severityNotice.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get severityNotice;

  /// No description provided for @severityCaution.
  ///
  /// In en, this message translates to:
  /// **'Be careful'**
  String get severityCaution;

  /// No description provided for @severitySevere.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get severitySevere;

  /// No description provided for @whenUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String whenUntil(String time);

  /// No description provided for @whenUntilDay.
  ///
  /// In en, this message translates to:
  /// **'Until {day}, {time}'**
  String whenUntilDay(String day, String time);

  /// No description provided for @whenSameDay.
  ///
  /// In en, this message translates to:
  /// **'{day}, {start} – {end}'**
  String whenSameDay(String day, String start, String end);

  /// No description provided for @whenDifferentDays.
  ///
  /// In en, this message translates to:
  /// **'{startDay} {start} – {endDay} {end}'**
  String whenDifferentDays(
    String startDay,
    String start,
    String endDay,
    String end,
  );

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search city'**
  String get searchCity;

  /// No description provided for @savedCities.
  ///
  /// In en, this message translates to:
  /// **'Saved cities'**
  String get savedCities;

  /// No description provided for @swipeToRemove.
  ///
  /// In en, this message translates to:
  /// **'Swipe left to remove'**
  String get swipeToRemove;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @bestMatch.
  ///
  /// In en, this message translates to:
  /// **'BEST MATCH'**
  String get bestMatch;

  /// No description provided for @currentTag.
  ///
  /// In en, this message translates to:
  /// **'CURRENT'**
  String get currentTag;

  /// No description provided for @otherPlaces.
  ///
  /// In en, this message translates to:
  /// **'OTHER PLACES'**
  String get otherPlaces;

  /// No description provided for @typeAtLeast2.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 letters'**
  String get typeAtLeast2;

  /// No description provided for @noCitiesFound.
  ///
  /// In en, this message translates to:
  /// **'No cities found'**
  String get noCitiesFound;

  /// No description provided for @searchResultsFor.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result for “{query}”} other{{count} results for “{query}”}}'**
  String searchResultsFor(int count, String query);

  /// No description provided for @peopleMillions.
  ///
  /// In en, this message translates to:
  /// **'{value}M people'**
  String peopleMillions(String value);

  /// No description provided for @peopleThousands.
  ///
  /// In en, this message translates to:
  /// **'{value}k people'**
  String peopleThousands(String value);

  /// No description provided for @peopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} people'**
  String peopleCount(int count);

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @notificationsNew.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get notificationsNew;

  /// No description provided for @notificationsEarlier.
  ///
  /// In en, this message translates to:
  /// **'EARLIER'**
  String get notificationsEarlier;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsAllClearBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing to plan around in {city} for the next two days.'**
  String notificationsAllClearBody(String city);

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When the forecast shows rain, wind, heat or anything else worth planning around, it will appear here.'**
  String get notificationsEmptyBody;

  /// No description provided for @forecastCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t check the forecast. {error}'**
  String forecastCheckFailed(String error);

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statusUpcoming;

  /// No description provided for @statusActiveNow.
  ///
  /// In en, this message translates to:
  /// **'Active now'**
  String get statusActiveNow;

  /// No description provided for @statusEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get statusEnded;

  /// No description provided for @statusNoLongerExpected.
  ///
  /// In en, this message translates to:
  /// **'No longer expected'**
  String get statusNoLongerExpected;

  /// No description provided for @endedAt.
  ///
  /// In en, this message translates to:
  /// **'Ended {day}, {time}'**
  String endedAt(String day, String time);

  /// No description provided for @forecastChanged.
  ///
  /// In en, this message translates to:
  /// **'The forecast changed'**
  String get forecastChanged;

  /// No description provided for @timeAgoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n}m'**
  String timeAgoMinutes(String n);

  /// No description provided for @timeAgoHours.
  ///
  /// In en, this message translates to:
  /// **'{n}h'**
  String timeAgoHours(String n);

  /// No description provided for @timeAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{n}d'**
  String timeAgoDays(String n);

  /// No description provided for @timeAgoWeeks.
  ///
  /// In en, this message translates to:
  /// **'{n}w'**
  String timeAgoWeeks(String n);

  /// No description provided for @foundJustNow.
  ///
  /// In en, this message translates to:
  /// **'Found just now'**
  String get foundJustNow;

  /// No description provided for @foundAgo.
  ///
  /// In en, this message translates to:
  /// **'Found {ago} ago'**
  String foundAgo(String ago);

  /// No description provided for @settingsUnitsDisplay.
  ///
  /// In en, this message translates to:
  /// **'Units & display'**
  String get settingsUnitsDisplay;

  /// No description provided for @settingsTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get settingsTemperature;

  /// No description provided for @settingsWindSpeed.
  ///
  /// In en, this message translates to:
  /// **'Wind speed'**
  String get settingsWindSpeed;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageNote.
  ///
  /// In en, this message translates to:
  /// **'Arabic translates the app and switches it to right-to-left.'**
  String get settingsLanguageNote;

  /// No description provided for @settingsLocationCache.
  ///
  /// In en, this message translates to:
  /// **'Location & cache'**
  String get settingsLocationCache;

  /// No description provided for @settingsUseLocation.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get settingsUseLocation;

  /// No description provided for @settingsUseLocationNote.
  ///
  /// In en, this message translates to:
  /// **'Shows the weather where you are. Asks for permission once.'**
  String get settingsUseLocationNote;

  /// No description provided for @settingsLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get settingsLastUpdated;

  /// No description provided for @settingsTodayAt.
  ///
  /// In en, this message translates to:
  /// **'Today, {clock}'**
  String settingsTodayAt(String clock);

  /// No description provided for @settingsYesterdayAt.
  ///
  /// In en, this message translates to:
  /// **'Yesterday, {clock}'**
  String settingsYesterdayAt(String clock);

  /// No description provided for @settingsClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cached data'**
  String get settingsClearCache;

  /// No description provided for @settingsClearCacheNote.
  ///
  /// In en, this message translates to:
  /// **'Removes the weather saved on this device. Your cities stay. You will be asked to confirm.'**
  String get settingsClearCacheNote;

  /// No description provided for @clearCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear cached data?'**
  String get clearCacheTitle;

  /// No description provided for @clearCacheBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the weather saved on this device. Your cities, notifications and settings stay. Fresh weather loads when you are online.'**
  String get clearCacheBody;

  /// No description provided for @settingsWeatherAlerts.
  ///
  /// In en, this message translates to:
  /// **'Weather alerts'**
  String get settingsWeatherAlerts;

  /// No description provided for @settingsWeatherAlertsNote.
  ///
  /// In en, this message translates to:
  /// **'Rain, wind, heat and other warnings from the forecast.'**
  String get settingsWeatherAlertsNote;

  /// No description provided for @pushBlockedNote.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for this app, so alerts only show when you open it.'**
  String get pushBlockedNote;

  /// No description provided for @settingsOpenNotifications.
  ///
  /// In en, this message translates to:
  /// **'Open notifications'**
  String get settingsOpenNotifications;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsApp;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsWeatherData.
  ///
  /// In en, this message translates to:
  /// **'Weather data'**
  String get settingsWeatherData;

  /// No description provided for @locationOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off for this app'**
  String get locationOffTitle;

  /// No description provided for @locationOffBody.
  ///
  /// In en, this message translates to:
  /// **'To show the weather where you are, allow location for this app in your device settings.'**
  String get locationOffBody;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied, so the switch stays off.'**
  String get locationDenied;

  /// No description provided for @locationServicesOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are off. Turn them on and try again.'**
  String get locationServicesOff;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not find your location. Check your signal and try again.'**
  String get locationFailed;

  /// No description provided for @locationMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationMessageTitle;

  /// No description provided for @alertWindTitleNotice.
  ///
  /// In en, this message translates to:
  /// **'Gusty wind'**
  String get alertWindTitleNotice;

  /// No description provided for @alertWindTitleCaution.
  ///
  /// In en, this message translates to:
  /// **'Strong gusts'**
  String get alertWindTitleCaution;

  /// No description provided for @alertWindTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Damaging gusts'**
  String get alertWindTitleSevere;

  /// No description provided for @alertWindDetail.
  ///
  /// In en, this message translates to:
  /// **'Gusts up to {speed}.'**
  String alertWindDetail(String speed);

  /// No description provided for @alertWindTipNotice.
  ///
  /// In en, this message translates to:
  /// **'Keep an eye on light items outside.'**
  String get alertWindTipNotice;

  /// No description provided for @alertWindTipCaution.
  ///
  /// In en, this message translates to:
  /// **'Bring in anything light from the balcony or garden.'**
  String get alertWindTipCaution;

  /// No description provided for @alertWindTipSevere.
  ///
  /// In en, this message translates to:
  /// **'Stay indoors if you can and keep away from trees and signs.'**
  String get alertWindTipSevere;

  /// No description provided for @alertRainLikelyTitle.
  ///
  /// In en, this message translates to:
  /// **'Rain likely'**
  String get alertRainLikelyTitle;

  /// No description provided for @alertRainLikelyDetail.
  ///
  /// In en, this message translates to:
  /// **'{chance}% chance of rain, up to {amount} mm an hour.'**
  String alertRainLikelyDetail(String chance, String amount);

  /// No description provided for @alertRainLikelyTip.
  ///
  /// In en, this message translates to:
  /// **'Pack an umbrella before you head out.'**
  String get alertRainLikelyTip;

  /// No description provided for @alertHeavyRainTitle.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain'**
  String get alertHeavyRainTitle;

  /// No description provided for @alertHeavyRainTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Very heavy rain'**
  String get alertHeavyRainTitleSevere;

  /// No description provided for @alertHeavyRainDetail.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount} mm of rain an hour.'**
  String alertHeavyRainDetail(String amount);

  /// No description provided for @alertHeavyRainTipNotice.
  ///
  /// In en, this message translates to:
  /// **'Allow extra time to get around.'**
  String get alertHeavyRainTipNotice;

  /// No description provided for @alertHeavyRainTipCaution.
  ///
  /// In en, this message translates to:
  /// **'Allow extra time and avoid low roads that flood.'**
  String get alertHeavyRainTipCaution;

  /// No description provided for @alertHeavyRainTipSevere.
  ///
  /// In en, this message translates to:
  /// **'Avoid travel if you can and stay away from flooded roads.'**
  String get alertHeavyRainTipSevere;

  /// No description provided for @alertLotsOfRainTitle.
  ///
  /// In en, this message translates to:
  /// **'A lot of rain'**
  String get alertLotsOfRainTitle;

  /// No description provided for @alertLotsOfRainTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Extreme rainfall'**
  String get alertLotsOfRainTitleSevere;

  /// No description provided for @alertLotsOfRainDetail.
  ///
  /// In en, this message translates to:
  /// **'{amount} mm of rain over 24 hours.'**
  String alertLotsOfRainDetail(String amount);

  /// No description provided for @alertLotsOfRainTipNotice.
  ///
  /// In en, this message translates to:
  /// **'Streets may stay wet for a while.'**
  String get alertLotsOfRainTipNotice;

  /// No description provided for @alertLotsOfRainTipCaution.
  ///
  /// In en, this message translates to:
  /// **'Flooding is possible in low-lying areas.'**
  String get alertLotsOfRainTipCaution;

  /// No description provided for @alertLotsOfRainTipSevere.
  ///
  /// In en, this message translates to:
  /// **'Serious flooding is possible, so stay away from rivers and low ground.'**
  String get alertLotsOfRainTipSevere;

  /// No description provided for @alertThunderstormTitle.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get alertThunderstormTitle;

  /// No description provided for @alertThunderstormTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm with hail'**
  String get alertThunderstormTitleSevere;

  /// No description provided for @alertThunderstormDetail.
  ///
  /// In en, this message translates to:
  /// **'Lightning and heavy rain are possible.'**
  String get alertThunderstormDetail;

  /// No description provided for @alertThunderstormDetailSevere.
  ///
  /// In en, this message translates to:
  /// **'Lightning, heavy rain and hail are possible.'**
  String get alertThunderstormDetailSevere;

  /// No description provided for @alertThunderstormTip.
  ///
  /// In en, this message translates to:
  /// **'Stay indoors and away from open ground and tall trees.'**
  String get alertThunderstormTip;

  /// No description provided for @alertThunderstormTipSevere.
  ///
  /// In en, this message translates to:
  /// **'Stay indoors and park your car under cover if you can.'**
  String get alertThunderstormTipSevere;

  /// No description provided for @alertStormPotentialTitle.
  ///
  /// In en, this message translates to:
  /// **'Storms could form'**
  String get alertStormPotentialTitle;

  /// No description provided for @alertStormPotentialDetail.
  ///
  /// In en, this message translates to:
  /// **'The air is unstable, so sudden storms are possible.'**
  String get alertStormPotentialDetail;

  /// No description provided for @alertStormPotentialTip.
  ///
  /// In en, this message translates to:
  /// **'Check the sky before heading out.'**
  String get alertStormPotentialTip;

  /// No description provided for @alertSnowTitle.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get alertSnowTitle;

  /// No description provided for @alertSnowTitleHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy snow'**
  String get alertSnowTitleHeavy;

  /// No description provided for @alertSnowDetail.
  ///
  /// In en, this message translates to:
  /// **'Snow is expected.'**
  String get alertSnowDetail;

  /// No description provided for @alertSnowDetailHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy snow is expected.'**
  String get alertSnowDetailHeavy;

  /// No description provided for @alertSnowTip.
  ///
  /// In en, this message translates to:
  /// **'Wear warm, waterproof shoes.'**
  String get alertSnowTip;

  /// No description provided for @alertSnowTipHeavy.
  ///
  /// In en, this message translates to:
  /// **'Take it slow on the road and allow extra time.'**
  String get alertSnowTipHeavy;

  /// No description provided for @alertHeavySnowfallTitle.
  ///
  /// In en, this message translates to:
  /// **'Heavy snowfall'**
  String get alertHeavySnowfallTitle;

  /// No description provided for @alertHeavySnowfallTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Very heavy snowfall'**
  String get alertHeavySnowfallTitleSevere;

  /// No description provided for @alertHeavySnowfallDetail.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount} cm of snow an hour.'**
  String alertHeavySnowfallDetail(String amount);

  /// No description provided for @alertHeavySnowfallTip.
  ///
  /// In en, this message translates to:
  /// **'Avoid travel if you can, and keep warm.'**
  String get alertHeavySnowfallTip;

  /// No description provided for @alertFreezingRainTitle.
  ///
  /// In en, this message translates to:
  /// **'Freezing rain'**
  String get alertFreezingRainTitle;

  /// No description provided for @alertFreezingRainTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Heavy freezing rain'**
  String get alertFreezingRainTitleSevere;

  /// No description provided for @alertFreezingRainDetail.
  ///
  /// In en, this message translates to:
  /// **'Rain freezes as it lands, so surfaces turn icy.'**
  String get alertFreezingRainDetail;

  /// No description provided for @alertFreezingRainTip.
  ///
  /// In en, this message translates to:
  /// **'Stay off the roads if you can and walk carefully.'**
  String get alertFreezingRainTip;

  /// No description provided for @alertIcyRoadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Icy roads'**
  String get alertIcyRoadsTitle;

  /// No description provided for @alertIcyRoadsDetail.
  ///
  /// In en, this message translates to:
  /// **'Wet ground near {temp}° can turn to ice.'**
  String alertIcyRoadsDetail(String temp);

  /// No description provided for @alertIcyRoadsTip.
  ///
  /// In en, this message translates to:
  /// **'Drive slowly and watch your step.'**
  String get alertIcyRoadsTip;

  /// No description provided for @alertColdTitleNotice.
  ///
  /// In en, this message translates to:
  /// **'Cold'**
  String get alertColdTitleNotice;

  /// No description provided for @alertColdTitleCaution.
  ///
  /// In en, this message translates to:
  /// **'Freezing temperatures'**
  String get alertColdTitleCaution;

  /// No description provided for @alertColdTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Extreme cold'**
  String get alertColdTitleSevere;

  /// No description provided for @alertColdDetail.
  ///
  /// In en, this message translates to:
  /// **'Down to {temp}°.'**
  String alertColdDetail(String temp);

  /// No description provided for @alertColdTipNotice.
  ///
  /// In en, this message translates to:
  /// **'Dress warmly.'**
  String get alertColdTipNotice;

  /// No description provided for @alertColdTipCaution.
  ///
  /// In en, this message translates to:
  /// **'Wear a warm coat and take it slow.'**
  String get alertColdTipCaution;

  /// No description provided for @alertColdTipSevere.
  ///
  /// In en, this message translates to:
  /// **'Limit time outside and cover up well.'**
  String get alertColdTipSevere;

  /// No description provided for @alertHeatTitleNotice.
  ///
  /// In en, this message translates to:
  /// **'Warm weather'**
  String get alertHeatTitleNotice;

  /// No description provided for @alertHeatTitleCaution.
  ///
  /// In en, this message translates to:
  /// **'Hot weather'**
  String get alertHeatTitleCaution;

  /// No description provided for @alertHeatTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Extreme heat'**
  String get alertHeatTitleSevere;

  /// No description provided for @alertHeatDetail.
  ///
  /// In en, this message translates to:
  /// **'Up to {temp}°.'**
  String alertHeatDetail(String temp);

  /// No description provided for @alertHeatTipNotice.
  ///
  /// In en, this message translates to:
  /// **'Drink water and find shade.'**
  String get alertHeatTipNotice;

  /// No description provided for @alertHeatTipCaution.
  ///
  /// In en, this message translates to:
  /// **'Drink plenty of water and stay out of the midday sun.'**
  String get alertHeatTipCaution;

  /// No description provided for @alertHeatTipSevere.
  ///
  /// In en, this message translates to:
  /// **'Avoid being outside in the afternoon.'**
  String get alertHeatTipSevere;

  /// No description provided for @alertFeelsLikeColdTitleNotice.
  ///
  /// In en, this message translates to:
  /// **'Cold wind chill'**
  String get alertFeelsLikeColdTitleNotice;

  /// No description provided for @alertFeelsLikeColdTitleCaution.
  ///
  /// In en, this message translates to:
  /// **'Bitter wind chill'**
  String get alertFeelsLikeColdTitleCaution;

  /// No description provided for @alertFeelsLikeColdTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Dangerous wind chill'**
  String get alertFeelsLikeColdTitleSevere;

  /// No description provided for @alertFeelsLikeHotTitleNotice.
  ///
  /// In en, this message translates to:
  /// **'Hot and humid'**
  String get alertFeelsLikeHotTitleNotice;

  /// No description provided for @alertFeelsLikeHotTitleCaution.
  ///
  /// In en, this message translates to:
  /// **'Very hot and humid'**
  String get alertFeelsLikeHotTitleCaution;

  /// No description provided for @alertFeelsLikeHotTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Dangerous heat'**
  String get alertFeelsLikeHotTitleSevere;

  /// No description provided for @alertFeelsLikeDetail.
  ///
  /// In en, this message translates to:
  /// **'It will feel like {temp}°.'**
  String alertFeelsLikeDetail(String temp);

  /// No description provided for @alertFeelsLikeColdTip.
  ///
  /// In en, this message translates to:
  /// **'Cover exposed skin when you go out.'**
  String get alertFeelsLikeColdTip;

  /// No description provided for @alertFeelsLikeHotTip.
  ///
  /// In en, this message translates to:
  /// **'Take breaks in the shade and drink water.'**
  String get alertFeelsLikeHotTip;

  /// No description provided for @alertTempSwingWarmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sharp warm-up'**
  String get alertTempSwingWarmTitle;

  /// No description provided for @alertTempSwingCoolTitle.
  ///
  /// In en, this message translates to:
  /// **'Sharp cooldown'**
  String get alertTempSwingCoolTitle;

  /// No description provided for @alertTempSwingWarmDetail.
  ///
  /// In en, this message translates to:
  /// **'About {temp}° warmer than the same time a day earlier.'**
  String alertTempSwingWarmDetail(String temp);

  /// No description provided for @alertTempSwingCoolDetail.
  ///
  /// In en, this message translates to:
  /// **'About {temp}° colder than the same time a day earlier.'**
  String alertTempSwingCoolDetail(String temp);

  /// No description provided for @alertTempSwingTip.
  ///
  /// In en, this message translates to:
  /// **'Dress in layers.'**
  String get alertTempSwingTip;

  /// No description provided for @alertWarmNightTitle.
  ///
  /// In en, this message translates to:
  /// **'Warm night'**
  String get alertWarmNightTitle;

  /// No description provided for @alertWarmNightDetail.
  ///
  /// In en, this message translates to:
  /// **'It stays around {temp}° overnight.'**
  String alertWarmNightDetail(String temp);

  /// No description provided for @alertWarmNightTip.
  ///
  /// In en, this message translates to:
  /// **'Keep your room ventilated and drink water.'**
  String get alertWarmNightTip;

  /// No description provided for @alertFogTitle.
  ///
  /// In en, this message translates to:
  /// **'Foggy'**
  String get alertFogTitle;

  /// No description provided for @alertFogDetail.
  ///
  /// In en, this message translates to:
  /// **'Fog is expected, so visibility will be low.'**
  String get alertFogDetail;

  /// No description provided for @alertFogTip.
  ///
  /// In en, this message translates to:
  /// **'Drive slowly with your lights on.'**
  String get alertFogTip;

  /// No description provided for @alertLowVisibilityTitleNotice.
  ///
  /// In en, this message translates to:
  /// **'Reduced visibility'**
  String get alertLowVisibilityTitleNotice;

  /// No description provided for @alertLowVisibilityTitleCaution.
  ///
  /// In en, this message translates to:
  /// **'Poor visibility'**
  String get alertLowVisibilityTitleCaution;

  /// No description provided for @alertLowVisibilityTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Very poor visibility'**
  String get alertLowVisibilityTitleSevere;

  /// No description provided for @alertLowVisibilityDetail.
  ///
  /// In en, this message translates to:
  /// **'Visibility down to {distance} m.'**
  String alertLowVisibilityDetail(String distance);

  /// No description provided for @alertLowVisibilityTip.
  ///
  /// In en, this message translates to:
  /// **'Drive slowly and keep your distance.'**
  String get alertLowVisibilityTip;

  /// No description provided for @alertUvTitleNotice.
  ///
  /// In en, this message translates to:
  /// **'High UV'**
  String get alertUvTitleNotice;

  /// No description provided for @alertUvTitleCaution.
  ///
  /// In en, this message translates to:
  /// **'Very high UV'**
  String get alertUvTitleCaution;

  /// No description provided for @alertUvTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Extreme UV'**
  String get alertUvTitleSevere;

  /// No description provided for @alertUvDetail.
  ///
  /// In en, this message translates to:
  /// **'UV index up to {index}.'**
  String alertUvDetail(String index);

  /// No description provided for @alertUvTipNotice.
  ///
  /// In en, this message translates to:
  /// **'Wear sunscreen and sunglasses.'**
  String get alertUvTipNotice;

  /// No description provided for @alertUvTipCaution.
  ///
  /// In en, this message translates to:
  /// **'Wear sunscreen and a hat, and seek shade at midday.'**
  String get alertUvTipCaution;

  /// No description provided for @alertUvTipSevere.
  ///
  /// In en, this message translates to:
  /// **'Avoid the sun around midday and cover up.'**
  String get alertUvTipSevere;

  /// No description provided for @alertPressureDropTitle.
  ///
  /// In en, this message translates to:
  /// **'Pressure dropping fast'**
  String get alertPressureDropTitle;

  /// No description provided for @alertPressureDropDetail.
  ///
  /// In en, this message translates to:
  /// **'Falling about {amount} hPa in 3 hours, which often comes before stormy weather.'**
  String alertPressureDropDetail(String amount);

  /// No description provided for @alertPressureDropTip.
  ///
  /// In en, this message translates to:
  /// **'Expect the weather to change soon.'**
  String get alertPressureDropTip;

  /// No description provided for @alertDustTitleNotice.
  ///
  /// In en, this message translates to:
  /// **'Dusty air'**
  String get alertDustTitleNotice;

  /// No description provided for @alertDustTitleCaution.
  ///
  /// In en, this message translates to:
  /// **'Dust storm'**
  String get alertDustTitleCaution;

  /// No description provided for @alertDustTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Severe dust storm'**
  String get alertDustTitleSevere;

  /// No description provided for @alertDustDetail.
  ///
  /// In en, this message translates to:
  /// **'Dust levels up to {amount} µg/m³.'**
  String alertDustDetail(String amount);

  /// No description provided for @alertDustTipNotice.
  ///
  /// In en, this message translates to:
  /// **'Sensitive people may want to stay indoors.'**
  String get alertDustTipNotice;

  /// No description provided for @alertDustTipCaution.
  ///
  /// In en, this message translates to:
  /// **'Keep windows closed and wear a mask outside.'**
  String get alertDustTipCaution;

  /// No description provided for @alertDustTipSevere.
  ///
  /// In en, this message translates to:
  /// **'Stay indoors and keep windows closed.'**
  String get alertDustTipSevere;

  /// No description provided for @alertAirQualityTitleNotice.
  ///
  /// In en, this message translates to:
  /// **'Unhealthy for sensitive people'**
  String get alertAirQualityTitleNotice;

  /// No description provided for @alertAirQualityTitleCaution.
  ///
  /// In en, this message translates to:
  /// **'Unhealthy air'**
  String get alertAirQualityTitleCaution;

  /// No description provided for @alertAirQualityTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Very unhealthy air'**
  String get alertAirQualityTitleSevere;

  /// No description provided for @alertAirQualityDetail.
  ///
  /// In en, this message translates to:
  /// **'Air quality index up to {index}.'**
  String alertAirQualityDetail(String index);

  /// No description provided for @alertAirQualityTip.
  ///
  /// In en, this message translates to:
  /// **'Limit time outside, especially with asthma or heart problems.'**
  String get alertAirQualityTip;

  /// No description provided for @alertHighWavesTitleNotice.
  ///
  /// In en, this message translates to:
  /// **'Rough sea'**
  String get alertHighWavesTitleNotice;

  /// No description provided for @alertHighWavesTitleCaution.
  ///
  /// In en, this message translates to:
  /// **'High waves'**
  String get alertHighWavesTitleCaution;

  /// No description provided for @alertHighWavesTitleSevere.
  ///
  /// In en, this message translates to:
  /// **'Dangerous waves'**
  String get alertHighWavesTitleSevere;

  /// No description provided for @alertHighWavesDetail.
  ///
  /// In en, this message translates to:
  /// **'Waves up to {height} m.'**
  String alertHighWavesDetail(String height);

  /// No description provided for @alertHighWavesTip.
  ///
  /// In en, this message translates to:
  /// **'Stay away from the shore and keep out of the water.'**
  String get alertHighWavesTip;

  /// No description provided for @settingsEffects.
  ///
  /// In en, this message translates to:
  /// **'Effects'**
  String get settingsEffects;

  /// No description provided for @settingsCardEffects.
  ///
  /// In en, this message translates to:
  /// **'Weather on cards'**
  String get settingsCardEffects;

  /// No description provided for @settingsCardEffectsNote.
  ///
  /// In en, this message translates to:
  /// **'Snow piles up, rain splashes and hail bounces on the glass cards.'**
  String get settingsCardEffectsNote;

  /// No description provided for @settingsSounds.
  ///
  /// In en, this message translates to:
  /// **'Weather sounds'**
  String get settingsSounds;

  /// No description provided for @settingsSoundsNote.
  ///
  /// In en, this message translates to:
  /// **'Rain, wind and thunder while the app is open.'**
  String get settingsSoundsNote;

  /// No description provided for @alertThunderstormRainDetail.
  ///
  /// In en, this message translates to:
  /// **'Lightning and heavy rain up to {amount} mm per hour are possible.'**
  String alertThunderstormRainDetail(String amount);

  /// No description provided for @alertThunderstormRainDetailSevere.
  ///
  /// In en, this message translates to:
  /// **'Lightning, hail and heavy rain up to {amount} mm per hour are possible.'**
  String alertThunderstormRainDetailSevere(String amount);

  /// No description provided for @tourCityTitle.
  ///
  /// In en, this message translates to:
  /// **'Your city'**
  String get tourCityTitle;

  /// No description provided for @tourCityBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to switch cities or add a new one.'**
  String get tourCityBody;

  /// No description provided for @tourHourlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Hour by hour'**
  String get tourHourlyTitle;

  /// No description provided for @tourHourlyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap an hour to preview how its sky looks.'**
  String get tourHourlyBody;

  /// No description provided for @tourAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather alerts'**
  String get tourAlertsTitle;

  /// No description provided for @tourAlertsBody.
  ///
  /// In en, this message translates to:
  /// **'Active warnings appear here. Tap to read them.'**
  String get tourAlertsBody;

  /// No description provided for @tourSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get tourSettingsTitle;

  /// No description provided for @tourSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Units, language, effects and sounds live here.'**
  String get tourSettingsBody;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tourDone;

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tourSkip;

  /// No description provided for @tourSection.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get tourSection;

  /// No description provided for @tourReplayTitle.
  ///
  /// In en, this message translates to:
  /// **'Replay app tour'**
  String get tourReplayTitle;

  /// No description provided for @tourReplayBody.
  ///
  /// In en, this message translates to:
  /// **'See the 4 tips again'**
  String get tourReplayBody;

  /// No description provided for @settingsBackgroundSounds.
  ///
  /// In en, this message translates to:
  /// **'Play in background'**
  String get settingsBackgroundSounds;

  /// No description provided for @settingsBackgroundSoundsNote.
  ///
  /// In en, this message translates to:
  /// **'Keep the sounds after leaving the app. The device may stop them.'**
  String get settingsBackgroundSoundsNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
