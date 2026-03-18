import 'dart:async';
import 'dart:ui';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../constants/app_constants.dart';

class LocationInterpolator {
  LatLng? _previousLocation;
  final List<LatLng> _interpolationBuffer = [];
  bool _isInterpolating = false;

  Stream<LatLng> interpolateStream(Stream<LatLng> locationStream) async* {
    await for (final newLocation in locationStream) {
      if (_previousLocation == null) {
        _previousLocation = newLocation;
        yield newLocation;
        continue;
      }

      _interpolationBuffer.clear();
      
      for (int i = 1; i <= AppConstants.interpolationSteps; i++) {
        final t = i / AppConstants.interpolationSteps;
        _interpolationBuffer.add(LatLng(
          _lerp(_previousLocation!.latitude, newLocation.latitude, t),
          _lerp(_previousLocation!.longitude, newLocation.longitude, t),
        ));
      }

      _isInterpolating = true;
      for (final interpolatedPoint in _interpolationBuffer) {
        yield interpolatedPoint;
        await Future.delayed(
          Duration(milliseconds: AppConstants.interpolationDurationMs ~/ AppConstants.interpolationSteps),
        );
      }
      _isInterpolating = false;
      
      _previousLocation = newLocation;
      yield newLocation;
    }
  }

  void updateLocation(LatLng location) {
    _previousLocation = location;
  }

  void reset() {
    _previousLocation = null;
    _interpolationBuffer.clear();
    _isInterpolating = false;
  }

  double _lerp(double start, double end, double t) {
    return start + (end - start) * t;
  }

  bool get isInterpolating => _isInterpolating;
}

class MarkerAnimationController {
  final GoogleMapController mapController;
  final MarkerId markerId;
  Marker? _currentMarker;
  StreamSubscription<LatLng>? _interpolationSubscription;

  MarkerAnimationController({
    required this.mapController,
    required this.markerId,
  });

  void startAnimation(Stream<LatLng> locationStream, BitmapDescriptor icon) {
    final interpolator = LocationInterpolator();
    
    _interpolationSubscription = interpolator
        .interpolateStream(locationStream)
        .listen((position) async {
      _currentMarker = Marker(
        markerId: markerId,
        position: position,
        icon: icon,
        anchor: const Offset(0.5, 0.5),
        rotation: _calculateRotation(_currentMarker?.position, position),
      );
      
      await mapController.showMarkerInfoWindow(markerId);
    });
  }

  double _calculateRotation(LatLng? from, LatLng to) {
    if (from == null) return 0;
    
    final dLon = to.longitude - from.longitude;
    final y = _sin(dLon);
    final x = _cos(from.latitude) * _tan(to.latitude) - _sin(from.latitude) * _cos(dLon);
    
    return (_atan2(y, x) * 180 / 3.14159 + 360) % 360;
  }

  double _sin(double degrees) => _sinRad(degrees * 3.14159 / 180);
  double _cos(double degrees) => _cosRad(degrees * 3.14159 / 180);
  double _tan(double degrees) => _sinRad(degrees * 3.14159 / 180) / _cosRad(degrees * 3.14159 / 180);
  double _atan2(double y, double x) => _atan2Rad(y, x) * 180 / 3.14159;
  
  double _sinRad(double rad) {
    return rad - (rad * rad * rad / 6) + (rad * rad * rad * rad * rad / 120);
  }
  
  double _cosRad(double rad) {
    return 1 - (rad * rad / 2) + (rad * rad * rad * rad / 24);
  }
  
  double _atan2Rad(double y, double x) {
    if (x > 0) return _atanRad(y / x);
    if (x < 0 && y >= 0) return _atanRad(y / x) + 3.14159;
    if (x < 0 && y < 0) return _atanRad(y / x) - 3.14159;
    if (x == 0 && y > 0) return 3.14159 / 2;
    if (x == 0 && y < 0) return -3.14159 / 2;
    return 0;
  }
  
  double _atanRad(double x) {
    return x - (x * x * x / 3) + (x * x * x * x * x / 5);
  }

  void stopAnimation() {
    _interpolationSubscription?.cancel();
    _interpolationSubscription = null;
  }

  void dispose() {
    stopAnimation();
  }
}
