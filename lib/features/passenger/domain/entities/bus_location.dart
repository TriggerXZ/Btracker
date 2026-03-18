import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class BusLocation extends Equatable {
  final String busId;
  final String tripId;
  final double latitude;
  final double longitude;
  final double speed;
  final double heading;
  final DateTime timestamp;
  final String? routeId;
  final String? routeName;

  const BusLocation({
    required this.busId,
    required this.tripId,
    required this.latitude,
    required this.longitude,
    required this.speed,
    required this.heading,
    required this.timestamp,
    this.routeId,
    this.routeName,
  });

  LatLng get latLng => LatLng(latitude, longitude);

  factory BusLocation.fromMap(Map<String, dynamic> map) {
    return BusLocation(
      busId: map['busId'] ?? '',
      tripId: map['tripId'] ?? '',
      latitude: (map['lat'] ?? map['latitude'] ?? 0).toDouble(),
      longitude: (map['lng'] ?? map['longitude'] ?? 0).toDouble(),
      speed: (map['speed'] ?? 0).toDouble(),
      heading: (map['heading'] ?? 0).toDouble(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        map['timestamp'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
      routeId: map['routeId'],
      routeName: map['routeName'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'busId': busId,
      'tripId': tripId,
      'lat': latitude,
      'lng': longitude,
      'speed': speed,
      'heading': heading,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'routeId': routeId,
      'routeName': routeName,
    };
  }

  BusLocation copyWith({
    String? busId,
    String? tripId,
    double? latitude,
    double? longitude,
    double? speed,
    double? heading,
    DateTime? timestamp,
    String? routeId,
    String? routeName,
  }) {
    return BusLocation(
      busId: busId ?? this.busId,
      tripId: tripId ?? this.tripId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      speed: speed ?? this.speed,
      heading: heading ?? this.heading,
      timestamp: timestamp ?? this.timestamp,
      routeId: routeId ?? this.routeId,
      routeName: routeName ?? this.routeName,
    );
  }

  @override
  List<Object?> get props => [busId, tripId, latitude, longitude, speed, heading, timestamp, routeId, routeName];
}
