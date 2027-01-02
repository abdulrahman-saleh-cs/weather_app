import 'package:weather_app/features/tour/data/repositories/tour_repository_impl.dart';
import 'package:weather_app/features/tour/domain/repositories/tour_repository.dart';
import 'package:weather_app/features/tour/presentation/manager/tour_cubit.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:weather_app/core/core.dart';
import 'package:weather_app/features/alerts/alerts.dart';
import 'package:weather_app/features/cities/cities.dart';
import 'package:weather_app/features/location/location.dart';
import 'package:weather_app/features/notifications/notifications.dart';
import 'package:weather_app/features/push/push.dart';
import 'package:weather_app/features/settings/settings.dart';
import 'package:weather_app/features/weather/data/data.dart';
import 'package:weather_app/features/weather/domain/domain.dart';
import 'package:weather_app/features/weather/presentation/manager/manager.dart';

final getIt = GetIt.instance;

void setUp() {
  //! Features - Weather

  // Bloc
  getIt.registerFactory<WeatherCubit>(
    () => WeatherCubit(getWeatherUseCase: getIt()),
  );

  // Use cases
  getIt.registerLazySingleton<GetWeather>(
    () => GetWeather(repository: getIt()),
  );

  // Repository
  getIt.registerLazySingleton<WeatherRepository>(
    () =>
        WeatherRepositoryImpl(
          remoteDataSource: getIt(),
          localDataSource: getIt(),
          networkInfo: getIt(),
        ),
  );

  // Data sources
  getIt.registerLazySingleton<WeatherRemoteDataSource>(
    () => WeatherRemoteDataSourceImpl(api: getIt()),
  );
  getIt.registerLazySingleton<WeatherLocalDataSource>(
    () => WeatherLocalDataSourceImpl(cache: getIt()),
  );

  //! Features - Cities

  // Bloc
  getIt.registerFactory<CitiesCubit>(
    () => CitiesCubit(
      searchCities: getIt(),
      getCitiesWeather: getIt(),
      getSavedCities: getIt(),
      saveCity: getIt(),
      removeCity: getIt(),
      getSelectedCity: getIt(),
      selectCity: getIt(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton<SearchCities>(
    () => SearchCities(repository: getIt()),
  );
  getIt.registerLazySingleton<GetCitiesWeather>(
    () => GetCitiesWeather(repository: getIt()),
  );
  getIt.registerLazySingleton<GetSavedCities>(
    () => GetSavedCities(repository: getIt()),
  );
  getIt.registerLazySingleton<SaveCity>(() => SaveCity(repository: getIt()));
  getIt.registerLazySingleton<RemoveCity>(
    () => RemoveCity(repository: getIt()),
  );
  getIt.registerLazySingleton<GetSelectedCity>(
    () => GetSelectedCity(repository: getIt()),
  );
  getIt.registerLazySingleton<SelectCity>(
    () => SelectCity(repository: getIt()),
  );

  // Repository
  getIt.registerLazySingleton<CityRepository>(
    () => CityRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  // Data sources
  // The language the user picked, read when a request is made.
  getIt.registerLazySingleton<LanguageCodeProvider>(
    () => LanguageCodeProvider(
      () => getIt<SettingsCubit>().state.settings.language.languageCode,
    ),
  );
  getIt.registerLazySingleton<CitiesRemoteDataSource>(
    () => CitiesRemoteDataSourceImpl(api: getIt(), language: getIt()),
  );
  getIt.registerLazySingleton<CitiesLocalDataSource>(
    () => CitiesLocalDataSourceImpl(cache: getIt()),
  );

  //! Features - Alerts

  // Bloc
  getIt.registerFactory<AlertsCubit>(() => AlertsCubit(getAlerts: getIt()));

  // Use cases
  getIt.registerLazySingleton<GetAlerts>(() => GetAlerts(repository: getIt()));

  // Repository
  getIt.registerLazySingleton<AlertRepository>(
    () => AlertRepositoryImpl(remoteDataSource: getIt(), networkInfo: getIt()),
  );

  // Data sources
  getIt.registerLazySingleton<AlertsRemoteDataSource>(
    () => AlertsRemoteDataSourceImpl(api: getIt()),
  );

  //! Features - Notifications

  // Bloc
  getIt.registerFactory<NotificationsCubit>(
    () => NotificationsCubit(
      getNotifications: getIt(),
      saveNotifications: getIt(),
      syncNotifications: getIt(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton<GetNotifications>(
    () => GetNotifications(repository: getIt()),
  );
  getIt.registerLazySingleton<SaveNotifications>(
    () => SaveNotifications(repository: getIt()),
  );
  getIt.registerLazySingleton<SyncNotifications>(
    () => const SyncNotifications(),
  );

  // Repository
  getIt.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(localDataSource: getIt()),
  );

  // Data sources
  getIt.registerLazySingleton<NotificationsLocalDataSource>(
    () => NotificationsLocalDataSourceImpl(cache: getIt()),
  );

  //! Features - Settings

  // Bloc. One instance for the whole app: the language changes the app itself.
  getIt.registerLazySingleton<SettingsCubit>(
    () => SettingsCubit(
      getSettings: getIt(),
      saveSettings: getIt(),
      getLastUpdated: getIt(),
      saveLastUpdated: getIt(),
      clearCachedData: getIt(),
      getAppVersion: getIt(),
      getCurrentLocation: getIt(),
      requestCurrentLocation: getIt(),
      openLocationSettings: getIt(),
      checkLocationAccess: getIt(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton<GetSettings>(
    () => GetSettings(repository: getIt()),
  );
  getIt.registerLazySingleton<SaveSettings>(
    () => SaveSettings(repository: getIt()),
  );
  getIt.registerLazySingleton<GetLastUpdated>(
    () => GetLastUpdated(repository: getIt()),
  );
  getIt.registerLazySingleton<SaveLastUpdated>(
    () => SaveLastUpdated(repository: getIt()),
  );
  getIt.registerLazySingleton<ClearCachedData>(
    () => ClearCachedData(repository: getIt()),
  );
  getIt.registerLazySingleton<GetAppVersion>(
    () => GetAppVersion(repository: getIt()),
  );

  // Repository
  getIt.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(
      localDataSource: getIt(),
      appInfoDataSource: getIt(),
    ),
  );

  // Data sources
  getIt.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSourceImpl(cache: getIt(), weatherCopy: getIt()),
  );
  getIt.registerLazySingleton<AppInfoDataSource>(
    () => AppInfoDataSourceImpl(),
  );

  //! Features - Location

  // Use cases
  getIt.registerLazySingleton<GetCurrentLocation>(
    () => GetCurrentLocation(repository: getIt()),
  );
  getIt.registerLazySingleton<RequestCurrentLocation>(
    () => RequestCurrentLocation(repository: getIt()),
  );
  getIt.registerLazySingleton<CheckLocationAccess>(
    () => CheckLocationAccess(repository: getIt()),
  );
  getIt.registerLazySingleton<OpenLocationSettings>(
    () => OpenLocationSettings(repository: getIt()),
  );

  // Repository
  getIt.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(service: getIt(), placeNames: getIt()),
  );

  // Data sources
  getIt.registerLazySingleton<PlaceNameRemoteDataSource>(
    () => PlaceNameRemoteDataSourceImpl(api: getIt(), language: getIt()),
  );

  //! Core
  getIt.registerLazySingleton<LocationService>(
    () => GeolocatorLocationService(),
  );
  getIt.registerLazySingleton<ApiConsumer>(() => DioConsumer(dio: getIt()));
  getIt.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(getIt()));
  getIt.registerLazySingleton<CacheHelper>(() => CacheHelper());
  // The sky shared by every screen. One instance for the whole app.
  getIt.registerLazySingleton<SkyCubit>(() => SkyCubit(cache: getIt()));
  // Push alerts (Android): Firebase is only touched by the data source.
  getIt.registerLazySingleton<PushRemoteDataSource>(
    () => PushRemoteDataSourceImpl(),
  );
  getIt.registerLazySingleton<PushRepository>(
    () => PushRepositoryImpl(remote: getIt()),
  );
  getIt.registerLazySingleton<PushCubit>(() {
    final settings = getIt<SettingsCubit>();
    PushInputs inputsOf(SettingsState s) => PushInputs(
      alertsOn: s.settings.weatherAlertsEnabled,
      language: s.settings.language.languageCode,
      temperatureUnit: s.settings.temperatureUnit.name,
      windUnit: s.settings.windSpeedUnit.name,
    );
    return PushCubit(
      repository: getIt(),
      initial: inputsOf(settings.state),
      changes: settings.stream.map(inputsOf).distinct(),
      openAppSettings: () => getIt<OpenLocationSettings>()(),
    );
  });
  // The names of the saved places in the app's language (shown, never saved
  // as the city's own name). It looks them up again when the language changes.
  getIt.registerLazySingleton<PlaceLabelsCubit>(
    () => PlaceLabelsCubit(
      searchCities: getIt(),
      cache: getIt(),
      language: getIt(),
      languageChanges: getIt<SettingsCubit>().stream
          .map((state) => state.settings.language.languageCode)
          .distinct(),
    ),
  );

  //! External
  // Without time limits a request on a bad connection can wait forever.
  getIt.registerLazySingleton(
    () => Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      ),
    ),
  );
  getIt.registerLazySingleton(() => InternetConnection());

  // The home screen walkthrough.
  getIt.registerLazySingleton<TourRepository>(
    () => TourRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton<TourCubit>(() => TourCubit(getIt()));
}
