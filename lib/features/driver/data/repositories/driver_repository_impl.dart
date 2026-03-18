import '../../domain/entities/driver_status.dart';
import '../../domain/repositories/driver_repository.dart';
import '../datasources/driver_location_remote.dart';

class DriverRepositoryImpl implements DriverRepository {
  final DriverLocationRemoteDataSource _remoteDataSource;

  DriverRepositoryImpl(this._remoteDataSource);

  @override
  void startLocationUpdates(String busId, String tripId) {
    _remoteDataSource.startLocationUpdates(busId, tripId);
  }

  @override
  void stopLocationUpdates() {
    _remoteDataSource.stopLocationUpdates();
  }

  @override
  Future<void> startTrip(String tripId, String busId, String routeId) async {
    await _remoteDataSource.startTrip(tripId, busId, routeId);
    await _remoteDataSource.updateBusStatus(busId, TripStatus.active, tripId: tripId);
  }

  @override
  Future<void> endTrip(String tripId) async {
    await _remoteDataSource.endTrip(tripId);
  }
}
