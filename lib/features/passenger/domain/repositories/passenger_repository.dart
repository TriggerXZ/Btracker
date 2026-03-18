import '../../domain/entities/bus_location.dart';

abstract class PassengerRepository {
  Stream<BusLocation> subscribeToBusLocation(String busId);
  Future<List<BusLocation>> getActiveBuses();
  Future<void> subscribeToRouteBuses(String routeId);
}
