import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/config/firebase_config.dart';
import 'features/passenger/presentation/bloc/map_cubit.dart';
import 'features/passenger/presentation/pages/home_page.dart';
import 'features/driver/presentation/pages/driver_home_page.dart';
import 'core/services/location_service.dart';
import 'core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await FirebaseConfig.initialize();
  
  final locationService = LocationService();
  final notificationService = NotificationService();
  
  await notificationService.initialize();
  await notificationService.requestPermission();
  
  runApp(BTrackerApp(
    locationService: locationService,
    notificationService: notificationService,
  ));
}

class BTrackerApp extends StatelessWidget {
  final LocationService locationService;
  final NotificationService notificationService;

  const BTrackerApp({
    super.key,
    required this.locationService,
    required this.notificationService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => MapCubit(
            repository: _createPassengerRepository(),
            locationService: locationService,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'BTracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2196F3),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2196F3),
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const AppSelector(),
      ),
    );
  }

  dynamic _createPassengerRepository() {
    return null;
  }
}

class AppSelector extends StatelessWidget {
  const AppSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.directions_bus, size: 80, color: Color(0xFF2196F3)),
            const SizedBox(height: 24),
            Text(
              'BTracker',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 48),
            FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PassengerHomePage()),
                );
              },
              icon: const Icon(Icons.person),
              label: const Text('Pasajero'),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DriverHomePage()),
                );
              },
              icon: const Icon(Icons.drive_eta),
              label: const Text('Conductor'),
            ),
          ],
        ),
      ),
    );
  }
}
