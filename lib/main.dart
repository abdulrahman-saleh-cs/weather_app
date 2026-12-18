import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/core.dart';
import 'package:weather_app/features/weather/presentation/pages/weather/weather.dart';
import 'core/services/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setUp();
  await getIt<CacheHelper>().init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // One sky for the whole app: the home screen sets it, and every screen
    // (home, cities, notifications) paints it behind itself.
    return BlocProvider.value(
      value: getIt<SkyCubit>(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        builder: (context, child) => OpenSkySplash(child: child!),
        home: const WeatherView(),
      ),
    );
  }
}
