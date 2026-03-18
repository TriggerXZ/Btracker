import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/location_service.dart';
import '../../domain/entities/driver_status.dart';

class DriverLocationState extends Equatable {
  final DriverStatus driverStatus;
  final double? currentLat;
  final double? currentLng;
  final double speed;
  final bool isTracking;

  const DriverLocationState({
    required this.driverStatus,
    this.currentLat,
    this.currentLng,
    this.speed = 0,
    this.isTracking = false,
  });

  DriverLocationState copyWith({
    DriverStatus? driverStatus,
    double? currentLat,
    double? currentLng,
    double? speed,
    bool? isTracking,
  }) {
    return DriverLocationState(
      driverStatus: driverStatus ?? this.driverStatus,
      currentLat: currentLat ?? this.currentLat,
      currentLng: currentLng ?? this.currentLng,
      speed: speed ?? this.speed,
      isTracking: isTracking ?? this.isTracking,
    );
  }

  @override
  List<Object?> get props => [driverStatus, currentLat, currentLng, speed, isTracking];
}

class DriverLocationCubit extends Cubit<DriverLocationState> {
  final LocationService _locationService;
  
  DriverLocationCubit({
    required LocationService locationService,
    required String driverId,
  })  : _locationService = locationService,
        super(DriverLocationState(
          driverStatus: DriverStatus(driverId: driverId),
        ));

  void startTracking(String busId, String tripId) {
    _locationService.startTracking();
    
    _locationService.locationStream.listen((locationData) {
      emit(state.copyWith(
        currentLat: locationData.latitude,
        currentLng: locationData.longitude,
        speed: locationData.speed,
      ));
    });

    emit(state.copyWith(isTracking: true));
  }

  void stopTracking() {
    _locationService.stopTracking();
    emit(state.copyWith(isTracking: false));
  }

  void updateStatus({
    String? busId,
    String? routeId,
    bool? isOnRoute,
    TripStatus? tripStatus,
  }) {
    emit(state.copyWith(
      driverStatus: state.driverStatus.copyWith(
        busId: busId,
        routeId: routeId,
        isOnRoute: isOnRoute,
        tripStatus: tripStatus,
      ),
    ));
  }

  @override
  Future<void> close() {
    _locationService.stopTracking();
    return super.close();
  }
}
