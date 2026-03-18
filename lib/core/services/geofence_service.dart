import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../utils/geo_utils.dart';
import '../constants/app_constants.dart';
import 'notification_service.dart';

class BusStop {
  final String id;
  final String name;
  final LatLng location;
  bool notified;

  BusStop({
    required this.id,
    required this.name,
    required this.location,
    this.notified = false,
  });
}

class GeofenceService {
  final NotificationService _notificationService;
  final Map<String, BusStop> _stops = {};
  final Set<String> _notifiedStops = {};

  GeofenceService(this._notificationService);

  void setStops(List<BusStop> stops) {
    _stops.clear();
    for (final stop in stops) {
      _stops[stop.id] = stop;
    }
  }

  void addStop(BusStop stop) {
    _stops[stop.id] = stop;
  }

  void removeStop(String stopId) {
    _stops.remove(stopId);
    _notifiedStops.remove(stopId);
  }

  void checkProximity({
    required double busLat,
    required double busLng,
    String? busId,
    String? routeName,
  }) {
    final busLocation = LatLng(busLat, busLng);
    final threshold = AppConstants.proximityThresholdMeters;

    for (final entry in _stops.entries) {
      final stop = entry.value;
      
      if (_notifiedStops.contains(stop.id)) continue;

      final distance = GeoUtils.calculateDistanceBetweenLatLng(
        busLocation,
        stop.location,
      );

      if (distance <= threshold) {
        _notifiedStops.add(stop.id);
        _sendProximityNotification(
          stopName: stop.name,
          distance: distance,
          busId: busId,
          routeName: routeName,
        );
      }
    }
  }

  void _sendProximityNotification({
    required String stopName,
    required double distance,
    String? busId,
    String? routeName,
  }) {
    final minutesAway = (distance / 80).ceil();
    final title = 'Bus cercano';
    final body = routeName != null
        ? 'El bus $routeName llega a $stopName en ~$minutesAway min'
        : 'Un bus llega a $stopName en ~$minutesAway min';

    _notificationService.showNotification(
      id: stopName.hashCode,
      title: title,
      body: body,
    );
  }

  void resetNotifications() {
    _notifiedStops.clear();
    for (final stop in _stops.values) {
      stop.notified = false;
    }
  }

  List<BusStop> getNearbyStops({
    required double lat,
    required double lng,
    double radiusMeters = 1000,
  }) {
    final userLocation = LatLng(lat, lng);
    return _stops.values.where((stop) {
      return GeoUtils.isWithinRadius(userLocation, stop.location, radiusMeters);
    }).toList();
  }

  void dispose() {
    _stops.clear();
    _notifiedStops.clear();
  }
}
