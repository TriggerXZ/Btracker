import 'package:equatable/equatable.dart';

enum TripStatus { idle, active, completed }

class DriverStatus extends Equatable {
  final String driverId;
  final String? busId;
  final String? currentTripId;
  final String? routeId;
  final bool isOnRoute;
  final TripStatus tripStatus;

  const DriverStatus({
    required this.driverId,
    this.busId,
    this.currentTripId,
    this.routeId,
    this.isOnRoute = false,
    this.tripStatus = TripStatus.idle,
  });

  DriverStatus copyWith({
    String? driverId,
    String? busId,
    String? currentTripId,
    String? routeId,
    bool? isOnRoute,
    TripStatus? tripStatus,
  }) {
    return DriverStatus(
      driverId: driverId ?? this.driverId,
      busId: busId ?? this.busId,
      currentTripId: currentTripId ?? this.currentTripId,
      routeId: routeId ?? this.routeId,
      isOnRoute: isOnRoute ?? this.isOnRoute,
      tripStatus: tripStatus ?? this.tripStatus,
    );
  }

  @override
  List<Object?> get props => [driverId, busId, currentTripId, routeId, isOnRoute, tripStatus];
}
