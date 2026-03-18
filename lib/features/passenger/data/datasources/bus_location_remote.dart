import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import '../../domain/entities/bus_location.dart';

class BusLocationRemoteDataSource {
  final FirebaseDatabase _database;
  final Map<String, StreamSubscription<DatabaseEvent>> _subscriptions = {};
  final Map<String, StreamController<BusLocation>> _controllers = {};

  BusLocationRemoteDataSource(this._database);

  Stream<BusLocation> subscribeToBusLocation(String busId) {
    if (_controllers.containsKey(busId)) {
      return _controllers[busId]!.stream;
    }

    final controller = StreamController<BusLocation>.broadcast();
    _controllers[busId] = controller;

    final ref = _database.ref('live_locations/$busId');
    
    _subscriptions[busId] = ref.onValue.listen((event) {
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        final location = BusLocation.fromMap(data);
        controller.add(location);
      }
    });

    return controller.stream;
  }

  Future<List<BusLocation>> getActiveBuses() async {
    final ref = _database.ref('live_locations');
    final snapshot = await ref.get();

    if (snapshot.value == null) return [];

    final data = Map<String, dynamic>.from(snapshot.value as Map);
    return data.entries.map((e) {
      final busData = Map<String, dynamic>.from(e.value as Map);
      return BusLocation.fromMap(busData);
    }).toList();
  }

  Stream<BusLocation> subscribeToRouteBuses(String routeId) {
    final controller = StreamController<BusLocation>.broadcast();

    _database.ref('live_locations').orderByChild('routeId').equalTo(routeId)
        .onValue
        .listen((event) {
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        for (final entry in data.entries) {
          final busData = Map<String, dynamic>.from(entry.value as Map);
          controller.add(BusLocation.fromMap(busData));
        }
      }
    });

    return controller.stream;
  }

  void unsubscribe(String busId) {
    _subscriptions[busId]?.cancel();
    _subscriptions.remove(busId);
    _controllers[busId]?.close();
    _controllers.remove(busId);
  }

  void unsubscribeAll() {
    for (final sub in _subscriptions.values) {
      sub.cancel();
    }
    _subscriptions.clear();
    for (final controller in _controllers.values) {
      controller.close();
    }
    _controllers.clear();
  }
}
