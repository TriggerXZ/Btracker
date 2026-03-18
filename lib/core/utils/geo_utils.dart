import 'dart:math';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class GeoUtils {
  static const double earthRadiusKm = 6371.0;

  static double calculateDistance(
    double lat1, double lon1,
    double lat2, double lon2,
  ) {
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) *
        sin(dLon / 2) * sin(dLon / 2);
    
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadiusKm * c * 1000;
  }

  static double calculateDistanceBetweenLatLng(LatLng start, LatLng end) {
    return calculateDistance(
      start.latitude, start.longitude,
      end.latitude, end.longitude,
    );
  }

  static LatLng getMidpoint(LatLng start, LatLng end) {
    final d = calculateDistanceBetweenLatLng(start, end) / 1000;
    final bearing = calculateBearing(start, end);
    return destinationPoint(start, d, bearing);
  }

  static double calculateBearing(LatLng start, LatLng end) {
    final lat1 = _toRadians(start.latitude);
    final lat2 = _toRadians(end.latitude);
    final dLon = _toRadians(end.longitude - start.longitude);
    
    final y = sin(dLon) * cos(lat2);
    final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);
    
    return (_toDegrees(atan2(y, x)) + 360) % 360;
  }

  static LatLng destinationPoint(LatLng start, double distanceKm, double bearing) {
    final angularDistance = distanceKm / earthRadiusKm;
    final bearingRad = _toRadians(bearing);
    final lat1 = _toRadians(start.latitude);
    final lon1 = _toRadians(start.longitude);
    
    final lat2 = asin(
      sin(lat1) * cos(angularDistance) +
      cos(lat1) * sin(angularDistance) * cos(bearingRad)
    );
    
    final lon2 = lon1 + atan2(
      sin(bearingRad) * sin(angularDistance) * cos(lat1),
      cos(angularDistance) - sin(lat1) * sin(lat2)
    );
    
    return LatLng(_toDegrees(lat2), _toDegrees(lon2));
  }

  static bool isWithinRadius(LatLng center, LatLng point, double radiusMeters) {
    return calculateDistanceBetweenLatLng(center, point) <= radiusMeters;
  }

  static double _toRadians(double degrees) => degrees * pi / 180;
  static double _toDegrees(double radians) => radians * 180 / pi;
}
