// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Daycast';

  @override
  String get refreshFailed => 'تعذّر التحديث. تحقق من اتصالك بالإنترنت.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get back => 'رجوع';

  @override
  String get cancel => 'إلغاء';

  @override
  String get clear => 'مسح';

  @override
  String get delete => 'حذف';

  @override
  String get ok => 'حسنًا';

  @override
  String get today => 'اليوم';

  @override
  String get tomorrow => 'غدًا';

  @override
  String get tomorrowInline => 'غدًا';

  @override
  String get dayWordToday => 'اليوم';

  @override
  String get dayWordYesterday => 'أمس';

  @override
  String get now => 'الآن';

  @override
  String get justNow => 'الآن';

  @override
  String get timeAm => 'ص';

  @override
  String get timePm => 'م';

  @override
  String get weekdayMon => 'الإثنين';

  @override
  String get weekdayTue => 'الثلاثاء';

  @override
  String get weekdayWed => 'الأربعاء';

  @override
  String get weekdayThu => 'الخميس';

  @override
  String get weekdayFri => 'الجمعة';

  @override
  String get weekdaySat => 'السبت';

  @override
  String get weekdaySun => 'الأحد';

  @override
  String get settings => 'الإعدادات';

  @override
  String get alerts => 'التنبيهات';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get cities => 'المدن';

  @override
  String get forecast => 'التوقعات';

  @override
  String get map => 'الخريطة';

  @override
  String get errorNoInternet => 'لا يوجد اتصال بالإنترنت';

  @override
  String get errorTimeout => 'انتهت مهلة الاتصال';

  @override
  String get errorUnexpected => 'حدث خطأ غير متوقع';

  @override
  String get currentLocation => 'الموقع الحالي';

  @override
  String get currentCity => 'المدينة الحالية';

  @override
  String get nextForecast => 'التوقعات القادمة';

  @override
  String get humidity => 'الرطوبة';

  @override
  String get wind => 'الرياح';

  @override
  String get rainChance => 'احتمال المطر';

  @override
  String get snowChance => 'احتمال الثلوج';

  @override
  String get sleetChance => 'احتمال المطر الثلجي';

  @override
  String get windUnitKmh => 'كم/س';

  @override
  String get windUnitMph => 'ميل/س';

  @override
  String get conditionClear => 'سماء صافية';

  @override
  String get conditionPartlyCloudy => 'غائم جزئيًا';

  @override
  String get conditionCloudy => 'غائم';

  @override
  String get conditionFog => 'ضباب';

  @override
  String get conditionDrizzle => 'رذاذ خفيف';

  @override
  String get conditionRain => 'مطر';

  @override
  String get conditionHeavyRain => 'أمطار غزيرة';

  @override
  String get conditionThunderstorm => 'عاصفة رعدية';

  @override
  String get conditionSnow => 'ثلوج';

  @override
  String get conditionSleet => 'مطر ثلجي';

  @override
  String get conditionHail => 'برَد';

  @override
  String get conditionWindy => 'رياح';

  @override
  String highLow(String high, String low) {
    return 'أعلى:‎$high°‎  أدنى:‎$low°‎';
  }

  @override
  String get alertsAllClear => 'كل شيء على ما يرام';

  @override
  String alertsNoneFor(String city) {
    return 'لا توجد تنبيهات لمدينة $city خلال اليومين القادمين.';
  }

  @override
  String alertsPlanAround(int count, String city) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'هناك $count أمر يستحق التخطيط له في $city خلال اليومين القادمين.',
      many:
          'هناك $count أمرًا يستحق التخطيط له في $city خلال اليومين القادمين.',
      few: 'هناك $count أمور تستحق التخطيط لها في $city خلال اليومين القادمين.',
      two: 'هناك أمران يستحقان التخطيط لهما في $city خلال اليومين القادمين.',
      one: 'هناك أمر واحد يستحق التخطيط له في $city خلال اليومين القادمين.',
    );
    return '$_temp0';
  }

  @override
  String get basedOnForecast => 'مبني على التوقعات الجوية، وليس تحذيرات رسمية.';

  @override
  String get severityNotice => 'للعلم';

  @override
  String get severityCaution => 'انتبه';

  @override
  String get severitySevere => 'مهم';

  @override
  String whenUntil(String time) {
    return 'حتى $time';
  }

  @override
  String whenUntilDay(String day, String time) {
    return 'حتى $day، $time';
  }

  @override
  String whenSameDay(String day, String start, String end) {
    return '$day، $start – $end';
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
  String get searchCity => 'ابحث عن مدينة';

  @override
  String get savedCities => 'المدن المحفوظة';

  @override
  String get swipeToRemove => 'اسحب لليسار للحذف';

  @override
  String get saved => 'محفوظة';

  @override
  String get bestMatch => 'أفضل نتيجة';

  @override
  String get currentTag => 'الحالية';

  @override
  String get otherPlaces => 'أماكن أخرى';

  @override
  String get typeAtLeast2 => 'اكتب حرفين على الأقل';

  @override
  String get noCitiesFound => 'لم يتم العثور على مدن';

  @override
  String searchResultsFor(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة عن “$query”',
      many: '$count نتيجة عن “$query”',
      few: '$count نتائج عن “$query”',
      two: 'نتيجتان عن “$query”',
      one: 'نتيجة واحدة عن “$query”',
    );
    return '$_temp0';
  }

  @override
  String peopleMillions(String value) {
    return '$value مليون نسمة';
  }

  @override
  String peopleThousands(String value) {
    return '$value ألف نسمة';
  }

  @override
  String peopleCount(int count) {
    return '$count نسمة';
  }

  @override
  String get markAllRead => 'تحديد الكل كمقروء';

  @override
  String get notificationsNew => 'جديد';

  @override
  String get notificationsEarlier => 'سابقًا';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات بعد';

  @override
  String notificationsAllClearBody(String city) {
    return 'لا شيء يستدعي التخطيط له في $city خلال اليومين القادمين.';
  }

  @override
  String get notificationsEmptyBody =>
      'عندما تُظهر التوقعات مطرًا أو رياحًا أو حرارة أو أي شيء يستحق التخطيط له، سيظهر هنا.';

  @override
  String forecastCheckFailed(String error) {
    return 'تعذّر فحص التوقعات. $error';
  }

  @override
  String get statusUpcoming => 'قادم';

  @override
  String get statusActiveNow => 'نشط الآن';

  @override
  String get statusEnded => 'انتهى';

  @override
  String get statusNoLongerExpected => 'لم يعد متوقعًا';

  @override
  String endedAt(String day, String time) {
    return 'انتهى $day، $time';
  }

  @override
  String get forecastChanged => 'تغيّرت التوقعات';

  @override
  String timeAgoMinutes(String n) {
    return '$n د';
  }

  @override
  String timeAgoHours(String n) {
    return '$n س';
  }

  @override
  String timeAgoDays(String n) {
    return '$n ي';
  }

  @override
  String timeAgoWeeks(String n) {
    return '$n أ';
  }

  @override
  String get foundJustNow => 'اكتُشف الآن';

  @override
  String foundAgo(String ago) {
    return 'اكتُشف منذ $ago';
  }

  @override
  String get settingsUnitsDisplay => 'الوحدات والعرض';

  @override
  String get settingsTemperature => 'درجة الحرارة';

  @override
  String get settingsWindSpeed => 'سرعة الرياح';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLanguageNote =>
      'العربية تترجم التطبيق وتحوّله إلى الاتجاه من اليمين إلى اليسار.';

  @override
  String get settingsLocationCache => 'الموقع والذاكرة المؤقتة';

  @override
  String get settingsUseLocation => 'استخدام الموقع الحالي';

  @override
  String get settingsUseLocationNote =>
      'يعرض الطقس في مكانك. يطلب الإذن مرة واحدة.';

  @override
  String get settingsLastUpdated => 'آخر تحديث';

  @override
  String settingsTodayAt(String clock) {
    return 'اليوم، $clock';
  }

  @override
  String settingsYesterdayAt(String clock) {
    return 'أمس، $clock';
  }

  @override
  String get settingsClearCache => 'مسح البيانات المؤقتة';

  @override
  String get settingsClearCacheNote =>
      'يزيل الطقس المحفوظ على هذا الجهاز. تبقى مدنك. سيُطلب منك التأكيد.';

  @override
  String get clearCacheTitle => 'مسح البيانات المؤقتة؟';

  @override
  String get clearCacheBody =>
      'سيؤدي هذا إلى إزالة الطقس المحفوظ على هذا الجهاز. تبقى مدنك وإشعاراتك وإعداداتك. يتم تحميل طقس جديد عند اتصالك بالإنترنت.';

  @override
  String get settingsWeatherAlerts => 'تنبيهات الطقس';

  @override
  String get settingsWeatherAlertsNote =>
      'تحذيرات المطر والرياح والحرارة وغيرها من التوقعات.';

  @override
  String get pushBlockedNote =>
      'الإشعارات محظورة لهذا التطبيق، لذلك تظهر التنبيهات فقط عند فتحه.';

  @override
  String get settingsOpenNotifications => 'فتح الإشعارات';

  @override
  String get settingsAbout => 'حول التطبيق';

  @override
  String get settingsApp => 'التطبيق';

  @override
  String get settingsVersion => 'الإصدار';

  @override
  String get settingsWeatherData => 'بيانات الطقس';

  @override
  String get locationOffTitle => 'الموقع متوقف لهذا التطبيق';

  @override
  String get locationOffBody =>
      'لعرض الطقس في مكانك، اسمح بالموقع لهذا التطبيق من إعدادات جهازك.';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get locationDenied => 'تم رفض إذن الموقع، لذلك يبقى المفتاح متوقفًا.';

  @override
  String get locationServicesOff =>
      'خدمات الموقع متوقفة. شغّلها وحاول مرة أخرى.';

  @override
  String get locationFailed =>
      'تعذّر تحديد موقعك. تحقق من الإشارة وحاول مرة أخرى.';

  @override
  String get locationMessageTitle => 'الموقع';

  @override
  String get alertWindTitleNotice => 'هبّات رياح قوية';

  @override
  String get alertWindTitleCaution => 'هبّات رياح قوية';

  @override
  String get alertWindTitleSevere => 'هبّات رياح مدمّرة';

  @override
  String alertWindDetail(String speed) {
    return 'هبّات رياح تصل إلى $speed.';
  }

  @override
  String get alertWindTipNotice => 'انتبه للأغراض الخفيفة في الخارج.';

  @override
  String get alertWindTipCaution => 'أدخل أي أغراض خفيفة من الشرفة أو الحديقة.';

  @override
  String get alertWindTipSevere =>
      'ابقَ في المنزل إن أمكن وابتعد عن الأشجار واللافتات.';

  @override
  String get alertRainLikelyTitle => 'الأمطار متوقعة';

  @override
  String alertRainLikelyDetail(String chance, String amount) {
    return 'احتمال هطول المطر $chance%، بمعدل يصل إلى $amount مم في الساعة.';
  }

  @override
  String get alertRainLikelyTip => 'خذ مظلة معك قبل الخروج.';

  @override
  String get alertHeavyRainTitle => 'أمطار غزيرة';

  @override
  String get alertHeavyRainTitleSevere => 'أمطار غزيرة جدًا';

  @override
  String alertHeavyRainDetail(String amount) {
    return 'أمطار تصل إلى $amount مم في الساعة.';
  }

  @override
  String get alertHeavyRainTipNotice => 'خصّص وقتًا إضافيًا للتنقل.';

  @override
  String get alertHeavyRainTipCaution =>
      'خصّص وقتًا إضافيًا وتجنّب الطرق المنخفضة التي تغمرها المياه.';

  @override
  String get alertHeavyRainTipSevere =>
      'تجنّب السفر إن أمكن وابتعد عن الطرق المغمورة.';

  @override
  String get alertLotsOfRainTitle => 'أمطار كثيرة';

  @override
  String get alertLotsOfRainTitleSevere => 'أمطار شديدة الغزارة';

  @override
  String alertLotsOfRainDetail(String amount) {
    return '$amount مم من الأمطار خلال 24 ساعة.';
  }

  @override
  String get alertLotsOfRainTipNotice => 'قد تبقى الشوارع مبللة لبعض الوقت.';

  @override
  String get alertLotsOfRainTipCaution =>
      'قد تحدث فيضانات في المناطق المنخفضة.';

  @override
  String get alertLotsOfRainTipSevere =>
      'قد تحدث فيضانات خطيرة، فابتعد عن مجاري المياه والمناطق المنخفضة.';

  @override
  String get alertThunderstormTitle => 'عاصفة رعدية';

  @override
  String get alertThunderstormTitleSevere => 'عاصفة رعدية مع برَد';

  @override
  String get alertThunderstormDetail => 'من المحتمل حدوث برق وأمطار غزيرة.';

  @override
  String get alertThunderstormDetailSevere =>
      'من المحتمل حدوث برق وأمطار غزيرة وبرَد.';

  @override
  String get alertThunderstormTip =>
      'ابقَ في المنزل وابتعد عن الأماكن المفتوحة والأشجار العالية.';

  @override
  String get alertThunderstormTipSevere =>
      'ابقَ في المنزل وأوقف سيارتك في مكان مسقوف إن أمكن.';

  @override
  String get alertStormPotentialTitle => 'احتمال تشكّل عواصف';

  @override
  String get alertStormPotentialDetail =>
      'الجو غير مستقر، لذا قد تحدث عواصف مفاجئة.';

  @override
  String get alertStormPotentialTip => 'تفقّد السماء قبل الخروج.';

  @override
  String get alertSnowTitle => 'ثلوج';

  @override
  String get alertSnowTitleHeavy => 'ثلوج كثيفة';

  @override
  String get alertSnowDetail => 'يُتوقع تساقط الثلوج.';

  @override
  String get alertSnowDetailHeavy => 'يُتوقع تساقط ثلوج كثيفة.';

  @override
  String get alertSnowTip => 'ارتدِ حذاءً دافئًا مقاومًا للماء.';

  @override
  String get alertSnowTipHeavy => 'قُد ببطء وخصّص وقتًا إضافيًا.';

  @override
  String get alertHeavySnowfallTitle => 'تساقط ثلوج كثيف';

  @override
  String get alertHeavySnowfallTitleSevere => 'تساقط ثلوج كثيف جدًا';

  @override
  String alertHeavySnowfallDetail(String amount) {
    return 'ثلوج تصل إلى $amount سم في الساعة.';
  }

  @override
  String get alertHeavySnowfallTip => 'تجنّب السفر إن أمكن وحافظ على دفئك.';

  @override
  String get alertFreezingRainTitle => 'مطر متجمد';

  @override
  String get alertFreezingRainTitleSevere => 'مطر متجمد غزير';

  @override
  String get alertFreezingRainDetail =>
      'يتجمد المطر عند ملامسته الأرض فتصبح الأسطح جليدية.';

  @override
  String get alertFreezingRainTip => 'تجنّب الطرق إن أمكن وامشِ بحذر.';

  @override
  String get alertIcyRoadsTitle => 'طرق جليدية';

  @override
  String alertIcyRoadsDetail(String temp) {
    return 'قد تتجمد الأرض الرطبة عند حوالي ‎$temp°‎.';
  }

  @override
  String get alertIcyRoadsTip => 'قُد ببطء وانتبه لخطواتك.';

  @override
  String get alertColdTitleNotice => 'طقس بارد';

  @override
  String get alertColdTitleCaution => 'درجات حرارة متجمدة';

  @override
  String get alertColdTitleSevere => 'برد شديد';

  @override
  String alertColdDetail(String temp) {
    return 'تنخفض إلى ‎$temp°‎.';
  }

  @override
  String get alertColdTipNotice => 'ارتدِ ملابس دافئة.';

  @override
  String get alertColdTipCaution => 'ارتدِ معطفًا دافئًا وخذ الأمور ببطء.';

  @override
  String get alertColdTipSevere => 'قلّل وقتك في الخارج وتغطَّ جيدًا.';

  @override
  String get alertHeatTitleNotice => 'طقس دافئ';

  @override
  String get alertHeatTitleCaution => 'طقس حار';

  @override
  String get alertHeatTitleSevere => 'حرارة شديدة';

  @override
  String alertHeatDetail(String temp) {
    return 'تصل إلى ‎$temp°‎.';
  }

  @override
  String get alertHeatTipNotice => 'اشرب الماء وابحث عن الظل.';

  @override
  String get alertHeatTipCaution =>
      'اشرب كميات كافية من الماء وتجنّب شمس الظهيرة.';

  @override
  String get alertHeatTipSevere => 'تجنّب الوجود في الخارج بعد الظهر.';

  @override
  String get alertFeelsLikeColdTitleNotice => 'طقس بارد مع الرياح';

  @override
  String get alertFeelsLikeColdTitleCaution => 'برد قارس مع الرياح';

  @override
  String get alertFeelsLikeColdTitleSevere => 'برودة رياح خطيرة';

  @override
  String get alertFeelsLikeHotTitleNotice => 'حار ورطب';

  @override
  String get alertFeelsLikeHotTitleCaution => 'حار جدًا ورطب';

  @override
  String get alertFeelsLikeHotTitleSevere => 'حرارة خطيرة';

  @override
  String alertFeelsLikeDetail(String temp) {
    return 'ستشعر وكأنها ‎$temp°‎.';
  }

  @override
  String get alertFeelsLikeColdTip => 'غطِّ بشرتك المكشوفة عند الخروج.';

  @override
  String get alertFeelsLikeHotTip => 'خذ استراحات في الظل واشرب الماء.';

  @override
  String get alertTempSwingWarmTitle => 'ارتفاع حاد في الحرارة';

  @override
  String get alertTempSwingCoolTitle => 'انخفاض حاد في الحرارة';

  @override
  String alertTempSwingWarmDetail(String temp) {
    return 'أدفأ بحوالي ‎$temp°‎ من نفس الوقت أمس.';
  }

  @override
  String alertTempSwingCoolDetail(String temp) {
    return 'أبرد بحوالي ‎$temp°‎ من نفس الوقت أمس.';
  }

  @override
  String get alertTempSwingTip => 'ارتدِ طبقات من الملابس.';

  @override
  String get alertWarmNightTitle => 'ليلة دافئة';

  @override
  String alertWarmNightDetail(String temp) {
    return 'تبقى الحرارة حوالي ‎$temp°‎ طوال الليل.';
  }

  @override
  String get alertWarmNightTip => 'حافظ على تهوية غرفتك واشرب الماء.';

  @override
  String get alertFogTitle => 'ضباب';

  @override
  String get alertFogDetail => 'يُتوقع ضباب، لذا ستكون الرؤية منخفضة.';

  @override
  String get alertFogTip => 'قُد ببطء مع تشغيل الأضواء.';

  @override
  String get alertLowVisibilityTitleNotice => 'رؤية منخفضة';

  @override
  String get alertLowVisibilityTitleCaution => 'رؤية ضعيفة';

  @override
  String get alertLowVisibilityTitleSevere => 'رؤية ضعيفة جدًا';

  @override
  String alertLowVisibilityDetail(String distance) {
    return 'تنخفض الرؤية إلى $distance م.';
  }

  @override
  String get alertLowVisibilityTip => 'قُد ببطء وحافظ على مسافة الأمان.';

  @override
  String get alertUvTitleNotice => 'أشعة فوق بنفسجية عالية';

  @override
  String get alertUvTitleCaution => 'أشعة فوق بنفسجية عالية جدًا';

  @override
  String get alertUvTitleSevere => 'أشعة فوق بنفسجية شديدة';

  @override
  String alertUvDetail(String index) {
    return 'مؤشر الأشعة فوق البنفسجية يصل إلى $index.';
  }

  @override
  String get alertUvTipNotice => 'استخدم واقي الشمس وارتدِ نظارة شمسية.';

  @override
  String get alertUvTipCaution =>
      'استخدم واقي الشمس وارتدِ قبعة، وابحث عن الظل وقت الظهيرة.';

  @override
  String get alertUvTipSevere => 'تجنّب الشمس وقت الظهيرة وغطِّ جسمك.';

  @override
  String get alertPressureDropTitle => 'انخفاض سريع في الضغط الجوي';

  @override
  String alertPressureDropDetail(String amount) {
    return 'ينخفض بحوالي $amount هكتوباسكال خلال 3 ساعات، وغالبًا ما يسبق ذلك طقسًا عاصفًا.';
  }

  @override
  String get alertPressureDropTip => 'توقّع تغيّر الطقس قريبًا.';

  @override
  String get alertDustTitleNotice => 'أجواء مغبرة';

  @override
  String get alertDustTitleCaution => 'عاصفة غبارية';

  @override
  String get alertDustTitleSevere => 'عاصفة غبارية شديدة';

  @override
  String alertDustDetail(String amount) {
    return 'مستويات الغبار تصل إلى $amount ميكروغرام/م³.';
  }

  @override
  String get alertDustTipNotice => 'قد يفضّل أصحاب الحساسية البقاء في المنزل.';

  @override
  String get alertDustTipCaution =>
      'أبقِ النوافذ مغلقة وارتدِ كمامة في الخارج.';

  @override
  String get alertDustTipSevere => 'ابقَ في المنزل وأبقِ النوافذ مغلقة.';

  @override
  String get alertAirQualityTitleNotice => 'غير صحي للفئات الحساسة';

  @override
  String get alertAirQualityTitleCaution => 'هواء غير صحي';

  @override
  String get alertAirQualityTitleSevere => 'هواء غير صحي جدًا';

  @override
  String alertAirQualityDetail(String index) {
    return 'مؤشر جودة الهواء يصل إلى $index.';
  }

  @override
  String get alertAirQualityTip =>
      'قلّل وقتك في الخارج، خاصة إن كنت تعاني من الربو أو مشاكل القلب.';

  @override
  String get alertHighWavesTitleNotice => 'بحر هائج';

  @override
  String get alertHighWavesTitleCaution => 'أمواج عالية';

  @override
  String get alertHighWavesTitleSevere => 'أمواج خطيرة';

  @override
  String alertHighWavesDetail(String height) {
    return 'أمواج يصل ارتفاعها إلى $height م.';
  }

  @override
  String get alertHighWavesTip => 'ابتعد عن الشاطئ وتجنّب النزول إلى الماء.';

  @override
  String get settingsEffects => 'التأثيرات';

  @override
  String get settingsCardEffects => 'الطقس على البطاقات';

  @override
  String get settingsCardEffectsNote =>
      'يتراكم الثلج ويتناثر المطر ويرتد البَرَد على البطاقات الزجاجية.';

  @override
  String get settingsSounds => 'أصوات الطقس';

  @override
  String get settingsSoundsNote => 'المطر والرياح والرعد أثناء فتح التطبيق.';

  @override
  String alertThunderstormRainDetail(String amount) {
    return 'من المحتمل حدوث برق وأمطار غزيرة تصل إلى $amount مم في الساعة.';
  }

  @override
  String alertThunderstormRainDetailSevere(String amount) {
    return 'من المحتمل حدوث برق وبرَد وأمطار غزيرة تصل إلى $amount مم في الساعة.';
  }

  @override
  String get tourCityTitle => 'مدينتك';

  @override
  String get tourCityBody => 'اضغط لتغيير المدينة أو إضافة مدينة جديدة.';

  @override
  String get tourHourlyTitle => 'ساعة بساعة';

  @override
  String get tourHourlyBody => 'اضغط على ساعة لترى شكل السماء وقتها.';

  @override
  String get tourAlertsTitle => 'تنبيهات الطقس';

  @override
  String get tourAlertsBody => 'تظهر التحذيرات هنا. اضغط لقراءتها.';

  @override
  String get tourSettingsTitle => 'على ذوقك';

  @override
  String get tourSettingsBody => 'الوحدات واللغة والتأثيرات والأصوات من هنا.';

  @override
  String get tourNext => 'التالي';

  @override
  String get tourDone => 'تم';

  @override
  String get tourSkip => 'تخطّي';

  @override
  String get tourSection => 'المساعدة';

  @override
  String get tourReplayTitle => 'إعادة جولة التطبيق';

  @override
  String get tourReplayBody => 'شاهد النصائح الأربع مجدداً';

  @override
  String get settingsBackgroundSounds => 'التشغيل في الخلفية';

  @override
  String get settingsBackgroundSoundsNote =>
      'استمرار الأصوات بعد الخروج من التطبيق. قد يوقفها الجهاز.';
}
