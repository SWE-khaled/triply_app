import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart' as fmap;
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart'
    as vector_tiles;
import 'package:latlong2/latlong.dart' as latlng;
import 'package:triply/features/tourist/home/view/home_screen.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/theme/app_theme_dark.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../../core/widgets/state_views.dart';

import '../../user_profile/view/profile_screen.dart';
import '../cubit/map_cubit.dart';
import '../cubit/map_state.dart';
import 'package:triply/core/routing/app_routes.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../model/place.dart';
import '../../community/view/community_view.dart';
import '../widget/map_filter_chips.dart';
import '../widget/map_place_marker.dart';
import '../widget/map_search_field.dart';
import '../widget/place_preview_card.dart';
import '../../place_details/view/place_details_view.dart';

/// Egypt-wide default camera used before any place is selected.
const _egyptCenter = latlng.LatLng(26.8206, 30.8025);
const _egyptZoom = 5.5;
const _focusedZoom = 12.0;
const _lightMapStyleUrl = 'https://tiles.openfreemap.org/styles/liberty';
const _darkMapStyleUrl = 'asset://assets/maps/triply_dark_style.json';

String mapStyleUrlForBrightness(Brightness brightness) =>
    brightness == Brightness.dark ? _darkMapStyleUrl : _lightMapStyleUrl;

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  MapCubit get controller => context.read<MapCubit>();
  late final TextEditingController searchController;
  final fmap.MapController _mapController = fmap.MapController();
  final Map<Brightness, Future<vector_tiles.Style>> _mapStyleRequests = {};
  Brightness? _mapBrightness;
  late Future<vector_tiles.Style> _mapStyleFuture;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
  }

  Future<vector_tiles.Style> _loadMapStyle(Brightness brightness) {
    final request = vector_tiles.StyleReader(
      uri: mapStyleUrlForBrightness(brightness),
      language: 'en',
      logger: const vector_tiles.Logger.console(),
    ).read();
    _mapStyleRequests[brightness] = request;
    return request;
  }

  void _retryMapStyle() {
    setState(() {
      _mapStyleFuture = _loadMapStyle(_mapBrightness!);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final brightness = Theme.of(context).brightness;
    if (_mapBrightness != brightness) {
      _mapBrightness = brightness;
      _mapStyleFuture =
          _mapStyleRequests[brightness] ?? _loadMapStyle(brightness);
    }
    if (searchController.text != controller.searchQuery) {
      searchController.text = controller.searchQuery;
    }
  }

  void _openPlaceDetail(Place place) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PlaceDetailScreen(placeId: place.id)),
    );
  }

  /// Real markers driven by cubit state (lat/lng from Place model).
  List<fmap.Marker> _markersFor(List<Place> places) {
    return places.map((place) {
      return fmap.Marker(
        point: latlng.LatLng(place.latitude, place.longitude),
        width: 40,
        height: 40,
        rotate: true,
        child: MapPlaceMarker(
          onTap: () {
            controller.selectPlace(place);
          },
        ),
      );
    }).toList();
  }

  /// Moves the camera to the currently selected place (or Egypt overview).
  void _focusSelected({double? zoom}) {
    final selected = controller.selectedPlace;
    if (selected == null) {
      _mapController.move(_egyptCenter, _egyptZoom);
    } else {
      _mapController.move(
        latlng.LatLng(selected.latitude, selected.longitude),
        zoom ?? _focusedZoom,
      );
    }
  }

  void _onSearchChanged(String v) {
    controller.setSearchQuery(v);
    _focusSelected();
  }

  void _onSearchSubmitted(String v) {
    controller.submitSearch(v);
    _focusSelected();
  }

  void _onFilterSelected(MapFilter filter) {
    controller.selectFilter(filter);
    _focusSelected();
  }

  @override
  void dispose() {
    searchController.dispose();
    for (final request in _mapStyleRequests.values) {
      request.then((style) => style.dispose()).ignore();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // map extends under the glass nav
      backgroundColor: AppThemeColors.resolve(
        context,
        light: Colors.white,
        dark: AppThemeDark.backgroundPrimary,
      ),
      body: SafeArea(
        bottom: false, // <-- let the map reach the bottom of the screen
        child: BlocBuilder<MapCubit, MapState>(
          builder: (context, state) {
            // Sealed states: only a ready catalog renders the map UI.
            return switch (state) {
              MapSuccessState() => _buildContent(state),
              MapErrorState(:final message) => _buildError(message),
              _ => const _MapSkeleton(),
            };
          },
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          } else if (index == 1) {
            Navigator.of(context).push(AppRoutes.myTrips());
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CommunityScreen()),
            );
          } else if (index == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          }
        },
      ),
    );
  }

  /// The existing dashboard content, unchanged — now fed from the
  /// success state fields instead of cubit getters.
  Widget _buildContent(MapSuccessState state) {
    final selected = state.selectedPlace;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: MapSearchField(
            controller: searchController,
            searchQuery: state.searchQuery,
            onChanged: _onSearchChanged,
            onSubmitted: _onSearchSubmitted,
            onClear: () {
              searchController.clear();
              controller.clearSearch();
              _focusSelected();
            },
          ),
        ),
        MapFilterChips(
          selectedFilter: state.selectedFilter,
          onFilterSelected: _onFilterSelected,
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Stack(
            children: [
              FutureBuilder<vector_tiles.Style>(
                future: _mapStyleFuture,
                builder: (context, snapshot) {
                  final style = snapshot.data;
                  if (style == null) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Card(
                          margin: const EdgeInsets.all(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Could not load the map style.'),
                                const SizedBox(height: 8),
                                Text(
                                  '${snapshot.error}',
                                  textAlign: TextAlign.center,
                                ),
                                TextButton(
                                  onPressed: _retryMapStyle,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return const Center(child: CircularProgressIndicator());
                  }

                  return fmap.FlutterMap(
                    mapController: _mapController,
                    options: fmap.MapOptions(
                      initialCenter: selected != null
                          ? latlng.LatLng(selected.latitude, selected.longitude)
                          : _egyptCenter,
                      initialZoom: selected != null ? _focusedZoom : _egyptZoom,
                    ),
                    children: [
                      vector_tiles.VectorTileLayer(
                        theme: style.theme,
                        tileProviders: style.providers,
                        rasterSources: style.rasterSources,
                        sprites: style.sprites,
                        glyphs: style.glyphs,
                        labelMode: vector_tiles.LabelMode.screen,
                        logger: const vector_tiles.Logger.console(),
                      ),
                      fmap.MarkerLayer(
                        markers: _markersFor(state.visiblePlaces),
                      ),
                    ],
                  );
                },
              ),

              if (selected != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 100, // keeps the card above the nav
                  child: PlacePreviewCard(
                    place: selected,
                    onTap: () => _openPlaceDetail(selected),
                    onViewDetails: () => _openPlaceDetail(selected),
                  ),
                ),
              if (state.visiblePlaces.isEmpty)
                const Positioned(
                  left: 16,
                  right: 16,
                  bottom: 100,
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No places found in Egypt.'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Catalog empty on both sources; [controller.retry] restarts the load.
  Widget _buildError(String message) {
    return AppErrorView(message: message, onRetry: controller.retry);
  }
}

class _MapSkeleton extends StatelessWidget {
  const _MapSkeleton();

  @override
  Widget build(BuildContext context) => AppShimmer(
    child: Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: ShimmerBox(
            width: double.infinity,
            height: 48,
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              ShimmerBox(width: 56, height: 32),
              SizedBox(width: 8),
              ShimmerBox(width: 90, height: 32),
              SizedBox(width: 8),
              ShimmerBox(width: 72, height: 32),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ShimmerBox(
            width: double.infinity,
            height: double.infinity,
            borderRadius: BorderRadius.zero,
            color: AppThemeColors.resolve(
              context,
              light: const Color(0xFFE7EDED),
              dark: AppThemeDark.surfaceElevated,
            ),
          ),
        ),
      ],
    ),
  );
}
