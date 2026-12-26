import 'dart:math' as math;

/// Great-circle distance between two points, in kilometres (haversine).
double distanceKm(
  double lat1,
  double lon1,
  double lat2,
  double lon2,
) {
  double rad(double degrees) => degrees * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLon = rad(lon2 - lon1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * 6371.0 * math.asin(math.sqrt(a));
}
