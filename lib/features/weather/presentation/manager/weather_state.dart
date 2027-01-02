import 'package:equatable/equatable.dart';
import 'package:weather_app/core/errors/failure.dart';
import 'package:weather_app/features/weather/domain/entities/entities.dart';

abstract class WeatherState extends Equatable {
  const WeatherState();

  @override
  List<Object?> get props => [];
}

class WeatherInitial extends WeatherState {}

class WeatherLoading extends WeatherState {
  const WeatherLoading({this.cityName = ''});

  /// The city being loaded, so the screen can show its name at once.
  final String cityName;

  @override
  List<Object?> get props => [cityName];
}

class WeatherSuccess extends WeatherState {
  const WeatherSuccess(this.weather, {this.selectedHour = 0, this.updatedAt});

  final WeatherEntity weather;
  final int selectedHour; // index into weather.hourlyForecast

  /// When this weather was loaded ("Last updated" in the settings).
  final DateTime? updatedAt;

  WeatherSuccess copyWith({int? selectedHour}) => WeatherSuccess(
    weather,
    selectedHour: selectedHour ?? this.selectedHour,
    updatedAt: updatedAt,
  );
  @override
  List<Object?> get props => [weather, selectedHour, updatedAt];
}

class WeatherFailure extends WeatherState {
  final String errMessage;
  final FailureType type;

  /// The city that could not be loaded.
  final String cityName;
  const WeatherFailure(
    this.errMessage, {
    this.type = FailureType.unexpected,
    this.cityName = '',
  });

  @override
  List<Object?> get props => [errMessage, type, cityName];
}
