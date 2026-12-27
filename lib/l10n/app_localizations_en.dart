// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Daycast';

  @override
  String get refreshFailed =>
      'Couldn\'t refresh. Check your internet connection.';

  @override
  String get retry => 'Retry';

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get clear => 'Clear';

  @override
  String get delete => 'Delete';

  @override
  String get ok => 'OK';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get tomorrowInline => 'tomorrow';

  @override
  String get dayWordToday => 'today';

  @override
  String get dayWordYesterday => 'yesterday';

  @override
  String get now => 'Now';

  @override
  String get justNow => 'Just now';

  @override
  String get timeAm => 'AM';

  @override
  String get timePm => 'PM';

  @override
  String get weekdayMon => 'Mon';

  @override
  String get weekdayTue => 'Tue';

  @override
  String get weekdayWed => 'Wed';

  @override
  String get weekdayThu => 'Thu';

  @override
  String get weekdayFri => 'Fri';

  @override
  String get weekdaySat => 'Sat';

  @override
  String get weekdaySun => 'Sun';

  @override
  String get settings => 'Settings';

  @override
  String get alerts => 'Alerts';

  @override
  String get notifications => 'Notifications';

  @override
  String get cities => 'Cities';

  @override
  String get forecast => 'Forecast';

  @override
  String get map => 'Map';

  @override
  String get errorNoInternet => 'No internet connection';

  @override
  String get errorTimeout => 'The connection timed out';

  @override
  String get errorUnexpected => 'An unexpected error occurred';

  @override
  String get currentLocation => 'Current location';

  @override
  String get currentCity => 'Current city';

  @override
  String get nextForecast => 'Next Forecast';

  @override
  String get humidity => 'Humidity';

  @override
  String get wind => 'Wind';

  @override
  String get rainChance => 'Rain chance';

  @override
  String get snowChance => 'Snow chance';

  @override
  String get sleetChance => 'Sleet chance';

  @override
  String get windUnitKmh => 'km/h';

  @override
  String get windUnitMph => 'mph';

  @override
  String get conditionClear => 'Clear sky';

  @override
  String get conditionPartlyCloudy => 'Partly cloudy';

  @override
  String get conditionCloudy => 'Cloudy';

  @override
  String get conditionFog => 'Foggy';

  @override
  String get conditionDrizzle => 'Light drizzle';

  @override
  String get conditionRain => 'Rain';

  @override
  String get conditionHeavyRain => 'Heavy rain';

  @override
  String get conditionThunderstorm => 'Thunderstorm';

  @override
  String get conditionSnow => 'Snow';

  @override
  String get conditionSleet => 'Sleet';

  @override
  String get conditionHail => 'Hail';

  @override
  String get conditionWindy => 'Windy';

  @override
  String highLow(String high, String low) {
    return 'H:$high°  L:$low°';
  }

  @override
  String get alertsAllClear => 'All clear';

  @override
  String alertsNoneFor(String city) {
    return 'No alerts for $city in the next two days.';
  }

  @override
  String alertsPlanAround(int count, String city) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things to plan around in $city over the next two days.',
      one: 'One thing to plan around in $city over the next two days.',
    );
    return '$_temp0';
  }

  @override
  String get basedOnForecast => 'Based on the forecast, not official warnings.';

  @override
  String get severityNotice => 'Good to know';

  @override
  String get severityCaution => 'Be careful';

  @override
  String get severitySevere => 'Important';

  @override
  String whenUntil(String time) {
    return 'Until $time';
  }

  @override
  String whenUntilDay(String day, String time) {
    return 'Until $day, $time';
  }

  @override
  String whenSameDay(String day, String start, String end) {
    return '$day, $start – $end';
  }

  @override
  String whenDifferentDays(
    String startDay,
    String start,
    String endDay,
    String end,
  ) {
    return '$startDay $start – $endDay $end';
  }

  @override
  String get searchCity => 'Search city';

  @override
  String get savedCities => 'Saved cities';

  @override
  String get swipeToRemove => 'Swipe left to remove';

  @override
  String get saved => 'Saved';

  @override
  String get bestMatch => 'BEST MATCH';

  @override
  String get currentTag => 'CURRENT';

  @override
  String get otherPlaces => 'OTHER PLACES';

  @override
  String get typeAtLeast2 => 'Type at least 2 letters';

  @override
  String get noCitiesFound => 'No cities found';

  @override
  String searchResultsFor(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results for “$query”',
      one: '1 result for “$query”',
    );
    return '$_temp0';
  }

  @override
  String peopleMillions(String value) {
    return '${value}M people';
  }

  @override
  String peopleThousands(String value) {
    return '${value}k people';
  }

  @override
  String peopleCount(int count) {
    return '$count people';
  }

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get notificationsNew => 'NEW';

  @override
  String get notificationsEarlier => 'EARLIER';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String notificationsAllClearBody(String city) {
    return 'Nothing to plan around in $city for the next two days.';
  }

  @override
  String get notificationsEmptyBody =>
      'When the forecast shows rain, wind, heat or anything else worth planning around, it will appear here.';

  @override
  String forecastCheckFailed(String error) {
    return 'Couldn’t check the forecast. $error';
  }

  @override
  String get statusUpcoming => 'Upcoming';

  @override
  String get statusActiveNow => 'Active now';

  @override
  String get statusEnded => 'Ended';

  @override
  String get statusNoLongerExpected => 'No longer expected';

  @override
  String endedAt(String day, String time) {
    return 'Ended $day, $time';
  }

  @override
  String get forecastChanged => 'The forecast changed';

  @override
  String timeAgoMinutes(String n) {
    return '${n}m';
  }

  @override
  String timeAgoHours(String n) {
    return '${n}h';
  }

  @override
  String timeAgoDays(String n) {
    return '${n}d';
  }

  @override
  String timeAgoWeeks(String n) {
    return '${n}w';
  }

  @override
  String get foundJustNow => 'Found just now';

  @override
  String foundAgo(String ago) {
    return 'Found $ago ago';
  }

  @override
  String get settingsUnitsDisplay => 'Units & display';

  @override
  String get settingsTemperature => 'Temperature';

  @override
  String get settingsWindSpeed => 'Wind speed';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageNote =>
      'Arabic translates the app and switches it to right-to-left.';

  @override
  String get settingsLocationCache => 'Location & cache';

  @override
  String get settingsUseLocation => 'Use current location';

  @override
  String get settingsUseLocationNote =>
      'Shows the weather where you are. Asks for permission once.';

  @override
  String get settingsLastUpdated => 'Last updated';

  @override
  String settingsTodayAt(String clock) {
    return 'Today, $clock';
  }

  @override
  String settingsYesterdayAt(String clock) {
    return 'Yesterday, $clock';
  }

  @override
  String get settingsClearCache => 'Clear cached data';

  @override
  String get settingsClearCacheNote =>
      'Removes the weather saved on this device. Your cities stay. You will be asked to confirm.';

  @override
  String get clearCacheTitle => 'Clear cached data?';

  @override
  String get clearCacheBody =>
      'This removes the weather saved on this device. Your cities, notifications and settings stay. Fresh weather loads when you are online.';

  @override
  String get settingsWeatherAlerts => 'Weather alerts';

  @override
  String get settingsWeatherAlertsNote =>
      'Rain, wind, heat and other warnings from the forecast.';

  @override
  String get pushBlockedNote =>
      'Notifications are blocked for this app, so alerts only show when you open it.';

  @override
  String get settingsOpenNotifications => 'Open notifications';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsApp => 'App';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsWeatherData => 'Weather data';

  @override
  String get locationOffTitle => 'Location is turned off for this app';

  @override
  String get locationOffBody =>
      'To show the weather where you are, allow location for this app in your device settings.';

  @override
  String get notNow => 'Not now';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get locationDenied =>
      'Location permission was denied, so the switch stays off.';

  @override
  String get locationServicesOff =>
      'Location services are off. Turn them on and try again.';

  @override
  String get locationFailed =>
      'Could not find your location. Check your signal and try again.';

  @override
  String get locationMessageTitle => 'Location';

  @override
  String get alertWindTitleNotice => 'Gusty wind';

  @override
  String get alertWindTitleCaution => 'Strong gusts';

  @override
  String get alertWindTitleSevere => 'Damaging gusts';

  @override
  String alertWindDetail(String speed) {
    return 'Gusts up to $speed.';
  }

  @override
  String get alertWindTipNotice => 'Keep an eye on light items outside.';

  @override
  String get alertWindTipCaution =>
      'Bring in anything light from the balcony or garden.';

  @override
  String get alertWindTipSevere =>
      'Stay indoors if you can and keep away from trees and signs.';

  @override
  String get alertRainLikelyTitle => 'Rain likely';

  @override
  String alertRainLikelyDetail(String chance, String amount) {
    return '$chance% chance of rain, up to $amount mm an hour.';
  }

  @override
  String get alertRainLikelyTip => 'Pack an umbrella before you head out.';

  @override
  String get alertHeavyRainTitle => 'Heavy rain';

  @override
  String get alertHeavyRainTitleSevere => 'Very heavy rain';

  @override
  String alertHeavyRainDetail(String amount) {
    return 'Up to $amount mm of rain an hour.';
  }

  @override
  String get alertHeavyRainTipNotice => 'Allow extra time to get around.';

  @override
  String get alertHeavyRainTipCaution =>
      'Allow extra time and avoid low roads that flood.';

  @override
  String get alertHeavyRainTipSevere =>
      'Avoid travel if you can and stay away from flooded roads.';

  @override
  String get alertLotsOfRainTitle => 'A lot of rain';

  @override
  String get alertLotsOfRainTitleSevere => 'Extreme rainfall';

  @override
  String alertLotsOfRainDetail(String amount) {
    return '$amount mm of rain over 24 hours.';
  }

  @override
  String get alertLotsOfRainTipNotice => 'Streets may stay wet for a while.';

  @override
  String get alertLotsOfRainTipCaution =>
      'Flooding is possible in low-lying areas.';

  @override
  String get alertLotsOfRainTipSevere =>
      'Serious flooding is possible, so stay away from rivers and low ground.';

  @override
  String get alertThunderstormTitle => 'Thunderstorm';

  @override
  String get alertThunderstormTitleSevere => 'Thunderstorm with hail';

  @override
  String get alertThunderstormDetail =>
      'Lightning and heavy rain are possible.';

  @override
  String get alertThunderstormDetailSevere =>
      'Lightning, heavy rain and hail are possible.';

  @override
  String get alertThunderstormTip =>
      'Stay indoors and away from open ground and tall trees.';

  @override
  String get alertThunderstormTipSevere =>
      'Stay indoors and park your car under cover if you can.';

  @override
  String get alertStormPotentialTitle => 'Storms could form';

  @override
  String get alertStormPotentialDetail =>
      'The air is unstable, so sudden storms are possible.';

  @override
  String get alertStormPotentialTip => 'Check the sky before heading out.';

  @override
  String get alertSnowTitle => 'Snow';

  @override
  String get alertSnowTitleHeavy => 'Heavy snow';

  @override
  String get alertSnowDetail => 'Snow is expected.';

  @override
  String get alertSnowDetailHeavy => 'Heavy snow is expected.';

  @override
  String get alertSnowTip => 'Wear warm, waterproof shoes.';

  @override
  String get alertSnowTipHeavy =>
      'Take it slow on the road and allow extra time.';

  @override
  String get alertHeavySnowfallTitle => 'Heavy snowfall';

  @override
  String get alertHeavySnowfallTitleSevere => 'Very heavy snowfall';

  @override
  String alertHeavySnowfallDetail(String amount) {
    return 'Up to $amount cm of snow an hour.';
  }

  @override
  String get alertHeavySnowfallTip => 'Avoid travel if you can, and keep warm.';

  @override
  String get alertFreezingRainTitle => 'Freezing rain';

  @override
  String get alertFreezingRainTitleSevere => 'Heavy freezing rain';

  @override
  String get alertFreezingRainDetail =>
      'Rain freezes as it lands, so surfaces turn icy.';

  @override
  String get alertFreezingRainTip =>
      'Stay off the roads if you can and walk carefully.';

  @override
  String get alertIcyRoadsTitle => 'Icy roads';

  @override
  String alertIcyRoadsDetail(String temp) {
    return 'Wet ground near $temp° can turn to ice.';
  }

  @override
  String get alertIcyRoadsTip => 'Drive slowly and watch your step.';

  @override
  String get alertColdTitleNotice => 'Cold';

  @override
  String get alertColdTitleCaution => 'Freezing temperatures';

  @override
  String get alertColdTitleSevere => 'Extreme cold';

  @override
  String alertColdDetail(String temp) {
    return 'Down to $temp°.';
  }

  @override
  String get alertColdTipNotice => 'Dress warmly.';

  @override
  String get alertColdTipCaution => 'Wear a warm coat and take it slow.';

  @override
  String get alertColdTipSevere => 'Limit time outside and cover up well.';

  @override
  String get alertHeatTitleNotice => 'Warm weather';

  @override
  String get alertHeatTitleCaution => 'Hot weather';

  @override
  String get alertHeatTitleSevere => 'Extreme heat';

  @override
  String alertHeatDetail(String temp) {
    return 'Up to $temp°.';
  }

  @override
  String get alertHeatTipNotice => 'Drink water and find shade.';

  @override
  String get alertHeatTipCaution =>
      'Drink plenty of water and stay out of the midday sun.';

  @override
  String get alertHeatTipSevere => 'Avoid being outside in the afternoon.';

  @override
  String get alertFeelsLikeColdTitleNotice => 'Cold wind chill';

  @override
  String get alertFeelsLikeColdTitleCaution => 'Bitter wind chill';

  @override
  String get alertFeelsLikeColdTitleSevere => 'Dangerous wind chill';

  @override
  String get alertFeelsLikeHotTitleNotice => 'Hot and humid';

  @override
  String get alertFeelsLikeHotTitleCaution => 'Very hot and humid';

  @override
  String get alertFeelsLikeHotTitleSevere => 'Dangerous heat';

  @override
  String alertFeelsLikeDetail(String temp) {
    return 'It will feel like $temp°.';
  }

  @override
  String get alertFeelsLikeColdTip => 'Cover exposed skin when you go out.';

  @override
  String get alertFeelsLikeHotTip =>
      'Take breaks in the shade and drink water.';

  @override
  String get alertTempSwingWarmTitle => 'Sharp warm-up';

  @override
  String get alertTempSwingCoolTitle => 'Sharp cooldown';

  @override
  String alertTempSwingWarmDetail(String temp) {
    return 'About $temp° warmer than the same time a day earlier.';
  }

  @override
  String alertTempSwingCoolDetail(String temp) {
    return 'About $temp° colder than the same time a day earlier.';
  }

  @override
  String get alertTempSwingTip => 'Dress in layers.';

  @override
  String get alertWarmNightTitle => 'Warm night';

  @override
  String alertWarmNightDetail(String temp) {
    return 'It stays around $temp° overnight.';
  }

  @override
  String get alertWarmNightTip => 'Keep your room ventilated and drink water.';

  @override
  String get alertFogTitle => 'Foggy';

  @override
  String get alertFogDetail => 'Fog is expected, so visibility will be low.';

  @override
  String get alertFogTip => 'Drive slowly with your lights on.';

  @override
  String get alertLowVisibilityTitleNotice => 'Reduced visibility';

  @override
  String get alertLowVisibilityTitleCaution => 'Poor visibility';

  @override
  String get alertLowVisibilityTitleSevere => 'Very poor visibility';

  @override
  String alertLowVisibilityDetail(String distance) {
    return 'Visibility down to $distance m.';
  }

  @override
  String get alertLowVisibilityTip => 'Drive slowly and keep your distance.';

  @override
  String get alertUvTitleNotice => 'High UV';

  @override
  String get alertUvTitleCaution => 'Very high UV';

  @override
  String get alertUvTitleSevere => 'Extreme UV';

  @override
  String alertUvDetail(String index) {
    return 'UV index up to $index.';
  }

  @override
  String get alertUvTipNotice => 'Wear sunscreen and sunglasses.';

  @override
  String get alertUvTipCaution =>
      'Wear sunscreen and a hat, and seek shade at midday.';

  @override
  String get alertUvTipSevere => 'Avoid the sun around midday and cover up.';

  @override
  String get alertPressureDropTitle => 'Pressure dropping fast';

  @override
  String alertPressureDropDetail(String amount) {
    return 'Falling about $amount hPa in 3 hours, which often comes before stormy weather.';
  }

  @override
  String get alertPressureDropTip => 'Expect the weather to change soon.';

  @override
  String get alertDustTitleNotice => 'Dusty air';

  @override
  String get alertDustTitleCaution => 'Dust storm';

  @override
  String get alertDustTitleSevere => 'Severe dust storm';

  @override
  String alertDustDetail(String amount) {
    return 'Dust levels up to $amount µg/m³.';
  }

  @override
  String get alertDustTipNotice => 'Sensitive people may want to stay indoors.';

  @override
  String get alertDustTipCaution =>
      'Keep windows closed and wear a mask outside.';

  @override
  String get alertDustTipSevere => 'Stay indoors and keep windows closed.';

  @override
  String get alertAirQualityTitleNotice => 'Unhealthy for sensitive people';

  @override
  String get alertAirQualityTitleCaution => 'Unhealthy air';

  @override
  String get alertAirQualityTitleSevere => 'Very unhealthy air';

  @override
  String alertAirQualityDetail(String index) {
    return 'Air quality index up to $index.';
  }

  @override
  String get alertAirQualityTip =>
      'Limit time outside, especially with asthma or heart problems.';

  @override
  String get alertHighWavesTitleNotice => 'Rough sea';

  @override
  String get alertHighWavesTitleCaution => 'High waves';

  @override
  String get alertHighWavesTitleSevere => 'Dangerous waves';

  @override
  String alertHighWavesDetail(String height) {
    return 'Waves up to $height m.';
  }

  @override
  String get alertHighWavesTip =>
      'Stay away from the shore and keep out of the water.';

  @override
  String get settingsEffects => 'Effects';

  @override
  String get settingsCardEffects => 'Weather on cards';

  @override
  String get settingsCardEffectsNote =>
      'Snow piles up, rain splashes and hail bounces on the glass cards.';

  @override
  String get settingsSounds => 'Weather sounds';

  @override
  String get settingsSoundsNote =>
      'Rain, wind and thunder while the app is open.';

  @override
  String alertThunderstormRainDetail(String amount) {
    return 'Lightning and heavy rain up to $amount mm per hour are possible.';
  }

  @override
  String alertThunderstormRainDetailSevere(String amount) {
    return 'Lightning, hail and heavy rain up to $amount mm per hour are possible.';
  }

  @override
  String get tourCityTitle => 'Your city';

  @override
  String get tourCityBody => 'Tap to switch cities or add a new one.';

  @override
  String get tourHourlyTitle => 'Hour by hour';

  @override
  String get tourHourlyBody => 'Tap an hour to preview how its sky looks.';

  @override
  String get tourAlertsTitle => 'Weather alerts';

  @override
  String get tourAlertsBody => 'Active warnings appear here. Tap to read them.';

  @override
  String get tourSettingsTitle => 'Make it yours';

  @override
  String get tourSettingsBody =>
      'Units, language, effects and sounds live here.';

  @override
  String get tourNext => 'Next';

  @override
  String get tourDone => 'Done';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourSection => 'Help';

  @override
  String get tourReplayTitle => 'Replay app tour';

  @override
  String get tourReplayBody => 'See the 4 tips again';

  @override
  String get settingsBackgroundSounds => 'Play in background';

  @override
  String get settingsBackgroundSoundsNote =>
      'Keep the sounds after leaving the app. The device may stop them.';
}
