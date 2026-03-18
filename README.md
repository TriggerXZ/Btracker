# BTracker - Plataforma de Tracking de Buses en Tiempo Real

## Descripción

Aplicación Flutter para seguimiento de buses en tiempo real con interpolación de movimiento estilo Uber, cálculo de ETA con tráfico real, y geofencing para notificaciones de proximidad.

## Requisitos Previos

- Flutter SDK 3.0+
- Node.js (opcional, para Firebase CLI)
- Cuenta de Google Cloud Platform
- Proyecto de Firebase

## Configuración

### 1. Variables de API

Edita `lib/core/config/api_keys.dart`:

```dart
class ApiKeys {
  static const String googleMapsApiKey = 'TU_GOOGLE_MAPS_API_KEY';
  static const String firebaseApiKey = 'TU_FIREBASE_API_KEY';
  static const String firebaseProjectId = 'TU_PROJECT_ID';
  static const String firebaseMessagingSenderId = 'TU_SENDER_ID';
  static const String firebaseAppId = 'TU_APP_ID';
}
```

### 2. Google Cloud Console - Habilitar APIs

- Maps SDK for Android
- Maps SDK for iOS
- Directions API
- Distance Matrix API
- Geocoding API

### 3. Firebase

1. Crea un proyecto en [Firebase Console](https://console.firebase.google.com)
2. Habilita **Cloud Firestore** y **Realtime Database**
3. Descarga `google-services.json` para Android
4. Descarga `GoogleService-Info.plist` para iOS

### 4. Permisos Android

El archivo `AndroidManifest.xml` ya incluye:
- `ACCESS_FINE_LOCATION`
- `ACCESS_COARSE_LOCATION`
- `ACCESS_BACKGROUND_LOCATION`
- `FOREGROUND_SERVICE`
- `POST_NOTIFICATIONS`

### 5. Permisos iOS

El archivo `Info.plist` ya incluye descripciones para:
- NSLocationWhenInUseUsageDescription
- NSLocationAlwaysAndWhenInUseUsageDescription

## Estructura del Proyecto

```
lib/
├── core/
│   ├── config/          # Configuración de APIs
│   ├── constants/       # Constantes de la app
│   ├── errors/         # Manejo de errores
│   ├── services/       # Location, Geofence, Notifications
│   └── utils/          # Interpolator, GeoUtils, ETA Calculator
├── features/
│   ├── driver/         # Módulo del conductor
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   └── passenger/     # Módulo del pasajero
│       ├── data/
│       ├── domain/
│       └── presentation/
└── main.dart
```

## Arquitectura

- **State Management**: flutter_bloc
- **Database**: Firebase Firestore + Realtime Database
- **Maps**: Google Maps Flutter
- **Location**: geolocator + flutter_background_service

## Interpolación (Smooth Movement)

El servicio de interpolación en `lib/core/utils/location_interpolator.dart` genera puntos intermedios entre dos coordenadas GPS para lograr movimiento suave del marker, evitando saltos bruscos.

```dart
final interpolator = LocationInterpolator();
interpolator.interpolateStream(locationStream).listen((position) {
  // Actualizar marker suavemente
});
```

## Firebase Realtime Database - Estructura

```json
{
  "live_locations": {
    "bus_001": {
      "busId": "bus_001",
      "tripId": "trip_001",
      "lat": 40.7128,
      "lng": -74.0060,
      "speed": 35.5,
      "heading": 90,
      "timestamp": 1699999999999,
      "routeId": "route_001"
    }
  },
  "trips": {
    "trip_001": {
      "busId": "bus_001",
      "routeId": "route_001",
      "status": "active",
      "startedAt": 1699999999000
    }
  }
}
```

## Firestore - Estructura

```
/cities/{cityId}
  - name
  - country

/cities/{cityId}/routes/{routeId}
  - name
  - description
  - polyline: [{lat, lng}]
  - stops: [{id, name, lat, lng, order}]
  - estimatedDuration

/cities/{cityId}/buses/{busId}
  - plate
  - capacity
  - model
  - currentTripId
```

## Ejecución

```bash
cd btracker
flutter pub get
flutter run
```

## Producción - Consideraciones

1. **API Keys**: Restringe las claves por package name / bundle ID
2. **Billing**: Configura alertas de facturación en Google Cloud
3. **Security**: Reglas de Firestore appropriate
4. **Battery**: El modo background optimiza el consumo
5. **Notifications**: Configura FCM para notificaciones push
