import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import '../../../../core/services/location_service.dart';
import '../../domain/entities/driver_status.dart';

class DriverLocationRemoteDataSource {
  final FirebaseDatabase _database;
  final LocationService _locationService;
  StreamSubscription<LocationData>? _locationSubscription;

  DriverLocationRemoteDataSource(this._database, this._locationService);

  void startLocationUpdates(String busId, String tripId) {
    _locationService.startTracking(
      intervalMs: 3000,
      distanceFilterMeters: 5,
    );

    _locationSubscription = _locationService.locationStream.listen((locationData) {
      _updateBusLocation(
        busId: busId,
        tripId: tripId,
        latitude: locationData.latitude,
        longitude: locationData.longitude,
        speed: locationData.speed,
        heading: locationData.heading,
      );
    });
  }

  Future<void> _updateBusLocation({
    required String busId,
    required String tripId,
    required double latitude,
    required double longitude,
    required double speed,
    required double heading,
  }) async {
    await _database.ref('live_locations/$busId').update({
      'busId': busId,
      'tripId': tripId,
      'lat': latitude,
      'lng': longitude,
      'speed': speed,
      'heading': heading,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  void stopLocationUpdates() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
    _locationService.stopTracking();
  }

  Future<void> updateBusStatus(String busId, TripStatus status, {String? tripId}) async {
    await _database.ref('buses/$busId').update({
      'status': status.name,
      if (tripId != null) 'currentTripId': tripId,
    });
  }

  Future<void> startTrip(String tripId, String busId, String routeId) async {
    await _database.ref('trips/$tripId').set({
      'busId': busId,
      'routeId': routeId,
      'status': 'active',
      'startedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> endTrip(String tripId) async {
    await _database.ref('trips/$tripId').update({
      'status': 'completed',
      'endedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }
}
