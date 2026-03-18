import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/utils/location_interpolator.dart';
import '../../domain/entities/bus_location.dart';
import '../../domain/entities/route.dart';
import '../../domain/repositories/passenger_repository.dart';
import 'map_state.dart';

class MapCubit extends Cubit<MapState> {
  final PassengerRepository _repository;
  final LocationService _locationService;
  final Map<String, StreamSubscription<BusLocation>> _busSubscriptions = {};
  final Map<String, MarkerAnimationController> _animationControllers = {};
  
  GoogleMapController? _mapController;
  BitmapDescriptor? _busIcon;

  MapCubit({
    required PassengerRepository repository,
    required LocationService locationService,
  })  : _repository = repository,
        _locationService = locationService,
        super(MapInitial());

  void setMapController(GoogleMapController controller) {
    _mapController = controller;
  }

  Future<void> initialize() async {
    emit(MapLoading());

    try {
      final hasPermission = await _locationService.requestPermission();
      if (!hasPermission) {
        emit(const MapError('Location permission denied'));
        return;
      }

      final userLocation = await _locationService.getCurrentLocation();
      if (userLocation == null) {
        emit(const MapError('Could not get user location'));
        return;
      }

      final userLatLng = LatLng(userLocation.latitude, userLocation.longitude);
      
      emit(MapLoaded(
        userLocation: userLatLng,
        availableRoutes: [],
      ));

      _startLocationTracking();
    } catch (e) {
      emit(MapError(e.toString()));
    }
  }

  void _startLocationTracking() {
    _locationService.startTracking();
    _locationService.locationStream.listen((locationData) {
      final currentState = state;
      if (currentState is MapLoaded) {
        emit(currentState.copyWith(
          userLocation: LatLng(locationData.latitude, locationData.longitude),
        ));
      }
    });
  }

  void setBusIcon(BitmapDescriptor icon) {
    _busIcon = icon;
  }

  Future<void> loadRoutes() async {
  }

  Future<void> selectRoute(Route route) async {
    final currentState = state;
    if (currentState is! MapLoaded) return;

    emit(currentState.copyWith(
      selectedRoute: route,
      busLocations: [],
    ));

    _subscribeToRouteBuses(route.id);
  }

  void _subscribeToRouteBuses(String routeId) {
    for (final sub in _busSubscriptions.values) {
      sub.cancel();
    }
    _busSubscriptions.clear();

    _repository.subscribeToRouteBuses(routeId);
  }

  void onBusLocationUpdate(BusLocation location) {
    final currentState = state;
    if (currentState is! MapLoaded) return;

    final updatedBuses = List<BusLocation>.from(currentState.busLocations);
    final index = updatedBuses.indexWhere((b) => b.busId == location.busId);
    
    if (index >= 0) {
      updatedBuses[index] = location;
    } else {
      updatedBuses.add(location);
    }

    final markers = _buildBusMarkers(updatedBuses);

    emit(currentState.copyWith(
      busLocations: updatedBuses,
      markers: markers,
    ));

    _updateBusMarkerAnimation(location);
  }

  Map<MarkerId, Marker> _buildBusMarkers(List<BusLocation> buses) {
    final markers = <MarkerId, Marker>{};

    for (final bus in buses) {
      markers[MarkerId(bus.busId)] = Marker(
        markerId: MarkerId(bus.busId),
        position: bus.latLng,
        icon: _busIcon ?? BitmapDescriptor.defaultMarker,
        anchor: const Offset(0.5, 0.5),
        rotation: bus.heading,
        infoWindow: InfoWindow(
          title: bus.routeName ?? 'Bus ${bus.busId}',
          snippet: '${bus.speed.toStringAsFixed(1)} km/h',
        ),
      );
    }

    return markers;
  }

  void _updateBusMarkerAnimation(BusLocation bus) {
    if (_mapController == null || _busIcon == null) return;

    if (_animationControllers.containsKey(bus.busId)) {
      return;
    }

    final controller = MarkerAnimationController(
      mapController: _mapController!,
      markerId: MarkerId(bus.busId),
    );

    _animationControllers[bus.busId] = controller;

    final locationStream = Stream<LatLng>.periodic(
      const Duration(seconds: 3),
      (_) => bus.latLng,
    );

    controller.startAnimation(locationStream, _busIcon!);
  }

  void selectBus(BusLocation bus) {
    final currentState = state;
    if (currentState is! MapLoaded) return;

    emit(currentState.copyWith(selectedBus: bus));

    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(bus.latLng, 17),
    );
  }

  void clearSelection() {
    final currentState = state;
    if (currentState is! MapLoaded) return;

    emit(MapLoaded(
      userLocation: currentState.userLocation,
      busLocations: currentState.busLocations,
      availableRoutes: currentState.availableRoutes,
      selectedRoute: null,
      selectedBus: null,
      markers: currentState.markers,
    ));
  }

  @override
  Future<void> close() async {
    for (final sub in _busSubscriptions.values) {
      await sub.cancel();
    }
    _busSubscriptions.clear();

    for (final controller in _animationControllers.values) {
      controller.dispose();
    }
    _animationControllers.clear();

    _locationService.stopTracking();
    _mapController?.dispose();

    return super.close();
  }
}
