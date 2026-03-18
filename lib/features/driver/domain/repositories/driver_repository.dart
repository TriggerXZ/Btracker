import '../../domain/entities/driver_status.dart';

abstract class DriverRepository {
  void startLocationUpdates(String busId, String tripId);
  void stopLocationUpdates();
  Future<void> startTrip(String tripId, String busId, String routeId);
  Future<void> endTrip(String tripId);
}
