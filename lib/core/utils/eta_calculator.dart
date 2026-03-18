import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../config/api_keys.dart';

class ETAInfo {
  final int durationSeconds;
  final int durationInTrafficSeconds;
  final int distanceMeters;
  final String? errorMessage;

  ETAInfo({
    required this.durationSeconds,
    required this.durationInTrafficSeconds,
    required this.distanceMeters,
    this.errorMessage,
  });

  bool get hasError => errorMessage != null;

  String get durationText {
    final minutes = durationSeconds ~/ 60;
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours}h ${remainingMinutes}min';
  }

  String get durationInTrafficText {
    final minutes = durationInTrafficSeconds ~/ 60;
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours}h ${remainingMinutes}min';
  }

  String get distanceText {
    if (distanceMeters < 1000) return '${distanceMeters}m';
    return '${(distanceMeters / 1000).toStringAsFixed(1)}km';
  }
}

class ETACalculator {
  static Future<ETAInfo> calculateETA({
    required LatLng origin,
    required LatLng destination,
    bool useTraffic = true,
  }) async {
    try {
      final uri = Uri.parse(
        'https://maps.googleapis.com/maps/api/distancematrix/json'
        '?origins=${origin.latitude},${origin.longitude}'
        '&destinations=${destination.latitude},${destination.longitude}'
        '&departure_time=now'
        '&traffic_model=best_guess'
        '&key=${ApiKeys.googleMapsApiKey}',
      );

      final response = await http.get(uri);

      if (response.statusCode != 200) {
        return ETAInfo(
          durationSeconds: 0,
          durationInTrafficSeconds: 0,
          distanceMeters: 0,
          errorMessage: 'HTTP Error: ${response.statusCode}',
        );
      }

      final data = json.decode(response.body);

      if (data['status'] != 'OK') {
        return ETAInfo(
          durationSeconds: 0,
          durationInTrafficSeconds: 0,
          distanceMeters: 0,
          errorMessage: 'API Error: ${data['status']}',
        );
      }

      final element = data['rows'][0]['elements'][0];

      if (element['status'] != 'OK') {
        return ETAInfo(
          durationSeconds: 0,
          durationInTrafficSeconds: 0,
          distanceMeters: 0,
          errorMessage: 'Element Error: ${element['status']}',
        );
      }

      return ETAInfo(
        durationSeconds: element['duration']['value'] ?? 0,
        durationInTrafficSeconds: useTraffic
            ? (element['duration_in_traffic']?['value'] ?? element['duration']['value'] ?? 0)
            : element['duration']['value'] ?? 0,
        distanceMeters: element['distance']['value'] ?? 0,
      );
    } catch (e) {
      return ETAInfo(
        durationSeconds: 0,
        durationInTrafficSeconds: 0,
        distanceMeters: 0,
        errorMessage: 'Exception: $e',
      );
    }
  }

  static Future<List<ETAInfo>> calculateMultipleETAs({
    required LatLng origin,
    required List<LatLng> destinations,
  }) async {
    if (destinations.isEmpty) return [];

    final destinationsStr = destinations
        .map((d) => '${d.latitude},${d.longitude}')
        .join('|');

    try {
      final uri = Uri.parse(
        'https://maps.googleapis.com/maps/api/distancematrix/json'
        '?origins=${origin.latitude},${origin.longitude}'
        '&destinations=$destinationsStr'
        '&departure_time=now'
        '&traffic_model=best_guess'
        '&key=${ApiKeys.googleMapsApiKey}',
      );

      final response = await http.get(uri);

      if (response.statusCode != 200) {
        return List.generate(
          destinations.length,
          (_) => ETAInfo(
            durationSeconds: 0,
            durationInTrafficSeconds: 0,
            distanceMeters: 0,
            errorMessage: 'HTTP Error',
          ),
        );
      }

      final data = json.decode(response.body);
      final elements = data['rows'][0]['elements'] as List;

      return elements.map((element) {
        if (element['status'] != 'OK') {
          return ETAInfo(
            durationSeconds: 0,
            durationInTrafficSeconds: 0,
            distanceMeters: 0,
            errorMessage: element['status'],
          );
        }
        return ETAInfo(
          durationSeconds: element['duration']['value'] ?? 0,
          durationInTrafficSeconds: element['duration_in_traffic']?['value'] ?? element['duration']['value'] ?? 0,
          distanceMeters: element['distance']['value'] ?? 0,
        );
      }).toList();
    } catch (e) {
      return List.generate(
        destinations.length,
        (_) => ETAInfo(
          durationSeconds: 0,
          durationInTrafficSeconds: 0,
          distanceMeters: 0,
          errorMessage: 'Exception: $e',
        ),
      );
    }
  }
}
