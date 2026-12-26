import 'package:equatable/equatable.dart';

class DailyForecastEntity extends Equatable {
  final String day;
  final int maxTemp;
  final int minTemp;
  final int weatherCode;

  const DailyForecastEntity({
    required this.day,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
  });

  @override
  List<Object?> get props => [day, maxTemp, minTemp, weatherCode];
}
