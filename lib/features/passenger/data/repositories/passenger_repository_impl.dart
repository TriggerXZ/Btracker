import 'dart:async';
import '../../domain/entities/bus_location.dart';
import '../../domain/repositories/passenger_repository.dart';
import '../datasources/bus_location_remote.dart';

class PassengerRepositoryImpl implements PassengerRepository {
  final BusLocationRemoteDataSource _remoteDataSource;
  final Map<String, StreamController<BusLocation>> _routeControllers = {};

  PassengerRepositoryImpl(this._remoteDataSource);

  @override
  Stream<BusLocation> subscribeToBusLocation(String busId) {
    return _remoteDataSource.subscribeToBusLocation(busId);
  }

  @override
  Future<List<BusLocation>> getActiveBuses() {
    return _remoteDataSource.getActiveBuses();
  }

  @override
  Future<void> subscribeToRouteBuses(String routeId) async {
    if (_routeControllers.containsKey(routeId)) return;

    final controller = StreamController<BusLocation>.broadcast();
    _routeControllers[routeId] = controller;

    _remoteDataSource.subscribeToRouteBuses(routeId).listen((location) {
      controller.add(location);
    });
  }

  void dispose() {
    _remoteDataSource.unsubscribeAll();
    for (final controller in _routeControllers.values) {
      controller.close();
    }
    _routeControllers.clear();
  }
}
