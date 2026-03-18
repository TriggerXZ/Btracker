import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/driver_status.dart';
import '../bloc/driver_location_cubit.dart';

class DriverHomePage extends StatelessWidget {
  const DriverHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DriverLocationCubit(
        locationService: _createLocationService(),
        driverId: 'driver_001',
      ),
      child: const _DriverHomeContent(),
    );
  }

  dynamic _createLocationService() {
    return null;
  }
}

class _DriverHomeContent extends StatefulWidget {
  const _DriverHomeContent();

  @override
  State<_DriverHomeContent> createState() => _DriverHomeContentState();
}

class _DriverHomeContentState extends State<_DriverHomeContent> {
  bool _isOnRoute = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel del Conductor'),
        centerTitle: true,
      ),
      body: BlocBuilder<DriverLocationCubit, DriverLocationState>(
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StatusCard(
                  isOnRoute: _isOnRoute,
                  onToggle: (value) {
                    setState(() {
                      _isOnRoute = value;
                    });
                    if (value) {
                      context.read<DriverLocationCubit>().updateStatus(
                        isOnRoute: true,
                        tripStatus: TripStatus.active,
                      );
                    } else {
                      context.read<DriverLocationCubit>().updateStatus(
                        isOnRoute: false,
                        tripStatus: TripStatus.idle,
                      );
                    }
                  },
                ),
                const SizedBox(height: 24),
                _InfoCard(
                  title: 'Ubicación Actual',
                  children: [
                    _InfoRow(
                      label: 'Latitud',
                      value: state.currentLat?.toStringAsFixed(6) ?? '--',
                    ),
                    _InfoRow(
                      label: 'Longitud',
                      value: state.currentLng?.toStringAsFixed(6) ?? '--',
                    ),
                    _InfoRow(
                      label: 'Velocidad',
                      value: '${state.speed.toStringAsFixed(1)} km/h',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _InfoCard(
                  title: 'Estado del Viaje',
                  children: [
                    _InfoRow(
                      label: 'Estado',
                      value: _isOnRoute ? 'En Ruta' : 'Fuera de Servicio',
                    ),
                    _InfoRow(
                      label: 'Tracking',
                      value: state.isTracking ? 'Activo' : 'Inactivo',
                    ),
                  ],
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _isOnRoute ? null : () => _startRoute(context),
                  icon: Icon(_isOnRoute ? Icons.stop : Icons.play_arrow),
                  label: Text(_isOnRoute ? 'Finalizar Ruta' : 'Iniciar Ruta'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _isOnRoute 
                        ? Theme.of(context).colorScheme.error 
                        : Theme.of(context).colorScheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _startRoute(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Iniciar Ruta'),
        content: const Text('¿Seleccione la ruta a operar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _isOnRoute = true;
              });
              context.read<DriverLocationCubit>().updateStatus(
                isOnRoute: true,
                tripStatus: TripStatus.active,
              );
            },
            child: const Text('Iniciar'),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final bool isOnRoute;
  final Function(bool) onToggle;

  const _StatusCard({
    required this.isOnRoute,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isOnRoute ? Colors.green : Colors.grey,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isOnRoute ? 'En Ruta' : 'Fuera de Servicio',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Activar Tracking'),
              subtitle: const Text('Compartir ubicación en tiempo real'),
              value: isOnRoute,
              onChanged: onToggle,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoCard({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
