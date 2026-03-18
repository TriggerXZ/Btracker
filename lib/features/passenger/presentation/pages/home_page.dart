import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../bloc/map_cubit.dart';
import '../bloc/map_state.dart';
import '../widgets/route_search_bar.dart';
import '../widgets/route_card.dart';
import '../../../../core/constants/app_constants.dart';

class PassengerHomePage extends StatefulWidget {
  const PassengerHomePage({super.key});

  @override
  State<PassengerHomePage> createState() => _PassengerHomePageState();
}

class _PassengerHomePageState extends State<PassengerHomePage> {
  final TextEditingController _searchController = TextEditingController();
  bool _showRoutes = true;

  @override
  void initState() {
    super.initState();
    context.read<MapCubit>().initialize();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<MapCubit, MapState>(
        builder: (context, state) {
          if (state is MapLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is MapError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48),
                  const SizedBox(height: 16),
                  Text(state.message),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.read<MapCubit>().initialize(),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          if (state is MapLoaded) {
            return Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: state.userLocation,
                    zoom: AppConstants.defaultZoom,
                  ),
                  onMapCreated: (controller) {
                    context.read<MapCubit>().setMapController(controller);
                  },
                  markers: state.markers.values.toSet(),
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                ),
                SafeArea(
                  child: Column(
                    children: [
                      RouteSearchBar(
                        onSearch: (query) {
                          setState(() {
                            _showRoutes = query.isNotEmpty;
                          });
                        },
                        recentSearches: const ['101', 'Ruta Central', 'Aeropuerto'],
                      ),
                      if (_showRoutes && state.availableRoutes.isNotEmpty)
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: state.availableRoutes.length,
                            itemBuilder: (context, index) {
                              final route = state.availableRoutes[index];
                              return RouteCard(
                                route: route,
                                isSelected: state.selectedRoute?.id == route.id,
                                onTap: () {
                                  context.read<MapCubit>().selectRoute(route);
                                  setState(() {
                                    _showRoutes = false;
                                  });
                                },
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  right: 16,
                  bottom: 24,
                  child: Column(
                    children: [
                      FloatingActionButton.small(
                        heroTag: 'location',
                        onPressed: () {
                          context.read<MapCubit>().initialize();
                        },
                        child: const Icon(Icons.my_location),
                      ),
                      if (state.selectedRoute != null) ...[
                        const SizedBox(height: 8),
                        FloatingActionButton(
                          heroTag: 'routes',
                          onPressed: () {
                            setState(() {
                              _showRoutes = !_showRoutes;
                            });
                          },
                          child: const Icon(Icons.directions),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
