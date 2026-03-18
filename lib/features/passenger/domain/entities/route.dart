import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class Route extends Equatable {
  final String id;
  final String cityId;
  final String name;
  final String description;
  final List<LatLng> polyline;
  final List<BusStop> stops;
  final int estimatedDurationMinutes;

  const Route({
    required this.id,
    required this.cityId,
    required this.name,
    required this.description,
    required this.polyline,
    required this.stops,
    required this.estimatedDurationMinutes,
  });

  factory Route.fromMap(Map<String, dynamic> map, String id) {
    final polylineData = map['polyline'] as List<dynamic>? ?? [];
    final stopsData = map['stops'] as List<dynamic>? ?? [];

    return Route(
      id: id,
      cityId: map['cityId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      polyline: polylineData.map((e) {
        final point = e as Map<String, dynamic>;
        return LatLng(
          (point['lat'] ?? point['latitude'] ?? 0).toDouble(),
          (point['lng'] ?? point['longitude'] ?? 0).toDouble(),
        );
      }).toList(),
      stops: stopsData.map((e) => BusStop.fromMap(e as Map<String, dynamic>)).toList(),
      estimatedDurationMinutes: map['estimatedDuration'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cityId': cityId,
      'name': name,
      'description': description,
      'polyline': polyline.map((e) => {'lat': e.latitude, 'lng': e.longitude}).toList(),
      'stops': stops.map((e) => e.toMap()).toList(),
      'estimatedDuration': estimatedDurationMinutes,
    };
  }

  @override
  List<Object?> get props => [id, cityId, name, description, polyline, stops, estimatedDurationMinutes];
}

class BusStop extends Equatable {
  final String id;
  final String routeId;
  final String name;
  final LatLng location;
  final int order;

  const BusStop({
    required this.id,
    required this.routeId,
    required this.name,
    required this.location,
    required this.order,
  });

  factory BusStop.fromMap(Map<String, dynamic> map) {
    return BusStop(
      id: map['id'] ?? '',
      routeId: map['routeId'] ?? '',
      name: map['name'] ?? '',
      location: LatLng(
        (map['lat'] ?? map['latitude'] ?? 0).toDouble(),
        (map['lng'] ?? map['longitude'] ?? 0).toDouble(),
      ),
      order: map['order'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'routeId': routeId,
      'name': name,
      'lat': location.latitude,
      'lng': location.longitude,
      'order': order,
    };
  }

  @override
  List<Object?> get props => [id, routeId, name, location, order];
}
