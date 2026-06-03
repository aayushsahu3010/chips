// lib/core/utils/gps_utils.dart
import 'dart:math';

double haversineDistance(
    double lat1, double lon1, double lat2, double lon2) {
  const r = 6371000.0; // earth radius in metres
  final dLat = _toRad(lat2 - lat1);
  final dLon = _toRad(lon2 - lon1);
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(_toRad(lat1)) * cos(_toRad(lat2)) *
          sin(dLon / 2) * sin(dLon / 2);
  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return r * c;
}

double _toRad(double deg) => deg * pi / 180;

const double kMaxAllowedDistanceMetres = 20.0;

bool isWithinAllowedRadius(
        double userLat, double userLon, double stationLat, double stationLon) =>
    haversineDistance(userLat, userLon, stationLat, stationLon) <=
        kMaxAllowedDistanceMetres;
