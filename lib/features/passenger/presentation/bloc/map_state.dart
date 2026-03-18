import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../domain/entities/bus_location.dart';
import '../../domain/entities/route.dart';

abstract class MapState extends Equatable {
  const MapState();

  @override
  List<Object?> get props => [];
}

class MapInitial extends MapState {}

class MapLoading extends MapState {}

class MapLoaded extends MapState {
  final LatLng userLocation;
  final List<BusLocation> busLocations;
  final List<Route> availableRoutes;
  final Route? selectedRoute;
  final BusLocation? selectedBus;
  final Map<MarkerId, Marker> markers;

  const MapLoaded({
    required this.userLocation,
    this.busLocations = const [],
    this.availableRoutes = const [],
    this.selectedRoute,
    this.selectedBus,
    this.markers = const {},
  });

  MapLoaded copyWith({
    LatLng? userLocation,
    List<BusLocation>? busLocations,
    List<Route>? availableRoutes,
    Route? selectedRoute,
    BusLocation? selectedBus,
    Map<MarkerId, Marker>? markers,
  }) {
    return MapLoaded(
      userLocation: userLocation ?? this.userLocation,
      busLocations: busLocations ?? this.busLocations,
      availableRoutes: availableRoutes ?? this.availableRoutes,
      selectedRoute: selectedRoute ?? this.selectedRoute,
      selectedBus: selectedBus ?? this.selectedBus,
      markers: markers ?? this.markers,
    );
  }

  @override
  List<Object?> get props => [userLocation, busLocations, availableRoutes, selectedRoute, selectedBus, markers];
}

class MapError extends MapState {
  final String message;

  const MapError(this.message);

  @override
  List<Object?> get props => [message];
}
