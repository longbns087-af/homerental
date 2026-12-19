import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/property.dart';
import '../services/directions_service.dart';
import '../state/tenant_app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/property_image.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    required this.appState,
    required this.onSelectProperty,
    this.initialProperty,
    this.showRouteInitially = false,
  });

  final TenantAppState appState;
  final ValueChanged<Property> onSelectProperty;
  final Property? initialProperty;
  final bool showRouteInitially;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _mapControllerCompleter = Completer();
  PageController? _cardController;

  PropertyType? _selectedType;
  String? _selectedPropertyId;
  bool _showRoute = false;

  bool get _isNativeGoogleMapsSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  List<Property> get _visibleProperties {
    final all = widget.appState.availableProperties;
    if (_selectedType == null) return all;
    return all.where((p) => p.type == _selectedType).toList();
  }

  Property? get _selectedProperty {
    final list = _visibleProperties;
    if (list.isEmpty) return null;
    if (_selectedPropertyId != null) {
      for (final p in list) {
        if (p.id == _selectedPropertyId) return p;
      }
    }
    return list.first;
  }

  @override
  void initState() {
    super.initState();
    _showRoute = widget.showRouteInitially;
    final initial = widget.initialProperty ??
        (widget.appState.availableProperties.isNotEmpty
            ? widget.appState.availableProperties.first
            : null);
    _selectedPropertyId = initial?.id;
    final initialIndex = _visibleProperties
        .indexWhere((p) => p.id == _selectedPropertyId)
        .clamp(0, (_visibleProperties.length - 1).clamp(0, 999));
    _cardController = PageController(
      viewportFraction: 0.88,
      initialPage: initialIndex,
    );
  }

  @override
  void didUpdateWidget(covariant MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialProperty != null &&
        widget.initialProperty?.id != oldWidget.initialProperty?.id) {
      _selectProperty(widget.initialProperty!, animateCard: true);
    }
    if (widget.showRouteInitially != oldWidget.showRouteInitially &&
        widget.showRouteInitially) {
      setState(() => _showRoute = true);
    }
  }

  @override
  void dispose() {
    _cardController?.dispose();
    super.dispose();
  }

  Future<void> _selectProperty(
    Property property, {
    bool animateCard = false,
  }) async {
    setState(() {
      _selectedPropertyId = property.id;
    });

    if (animateCard && _cardController != null) {
      final index =
          _visibleProperties.indexWhere((p) => p.id == property.id);
      if (index >= 0 && _cardController!.hasClients) {
        _cardController!.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    }

    if (_mapControllerCompleter.isCompleted) {
      final controller = await _mapControllerCompleter.future;
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(property.latitude, property.longitude),
          14.5,
        ),
      );
    }
  }

  Future<void> _fitAllProperties() async {
    final properties = _visibleProperties;
    if (properties.isEmpty || !_mapControllerCompleter.isCompleted) return;

    double minLat = properties.first.latitude;
    double maxLat = properties.first.latitude;
    double minLng = properties.first.longitude;
    double maxLng = properties.first.longitude;

    for (final p in properties) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    final controller = await _mapControllerCompleter.future;
    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        70,
      ),
    );
  }

  Future<void> _launchDirections(Property property) async {
    final launched = await DirectionsService.openGoogleMapsDirections(
      destinationLat: property.latitude,
      destinationLng: property.longitude,
      originLat: widget.appState.userLatitude,
      originLng: widget.appState.userLongitude,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to open external Maps. Route preview enabled for ${property.title}.',
          ),
        ),
      );
      setState(() => _showRoute = true);
    }
  }

  Set<Marker> _buildMarkers(List<Property> properties, Property? selected) {
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('user_origin'),
        position: LatLng(
          widget.appState.userLatitude,
          widget.appState.userLongitude,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: const InfoWindow(title: 'Your Location'),
      ),
    };

    for (final property in properties) {
      final isSelected = selected?.id == property.id;
      markers.add(
        Marker(
          markerId: MarkerId(property.id),
          position: LatLng(property.latitude, property.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            isSelected ? BitmapDescriptor.hueRose : BitmapDescriptor.hueGreen,
          ),
          infoWindow: InfoWindow(
            title: '\$${property.monthlyRent}/mo · ${property.title}',
            snippet: property.neighborhood,
            onTap: () => widget.onSelectProperty(property),
          ),
          onTap: () => _selectProperty(property, animateCard: true),
        ),
      );
    }
    return markers;
  }

  Set<Polyline> _buildPolylines(Property? selected) {
    if (!_showRoute || selected == null) return const {};
    final points = DirectionsService.buildPreviewRoutePoints(
      origin: LatLng(
        widget.appState.userLatitude,
        widget.appState.userLongitude,
      ),
      destination: LatLng(selected.latitude, selected.longitude),
    );
    return {
      Polyline(
        polylineId: PolylineId('route_${selected.id}'),
        points: points,
        color: AppColors.accent,
        width: 5,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final properties = _visibleProperties;
    final selected = _selectedProperty;
    final initialTarget = selected != null
        ? LatLng(selected.latitude, selected.longitude)
        : LatLng(
            widget.appState.userLatitude,
            widget.appState.userLongitude,
          );

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: _isNativeGoogleMapsSupported
                ? GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: initialTarget,
                      zoom: 13.0,
                    ),
                    markers: _buildMarkers(properties, selected),
                    polylines: _buildPolylines(selected),
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                    onMapCreated: (controller) {
                      if (!_mapControllerCompleter.isCompleted) {
                        _mapControllerCompleter.complete(controller);
                      }
                    },
                  )
                : _InteractiveMapFallbackCanvas(
                    properties: properties,
                    selectedProperty: selected,
                    userLat: widget.appState.userLatitude,
                    userLng: widget.appState.userLongitude,
                    showRoute: _showRoute,
                    onTapProperty: (p) =>
                        _selectProperty(p, animateCard: true),
                  ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Row(
                    children: [
                      if (Navigator.of(context).canPop()) ...[
                        Material(
                          color: AppColors.surface,
                          shape: const CircleBorder(),
                          elevation: 3,
                          child: IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.map_rounded,
                                size: 18,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${properties.length} Homes in ${widget.appState.currentCity}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _MapFilterPill(
                        label: 'All',
                        selected: _selectedType == null,
                        onTap: () => setState(() => _selectedType = null),
                      ),
                      ...PropertyType.values.map((type) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: _MapFilterPill(
                            label: type.label,
                            selected: _selectedType == type,
                            onTap: () {
                              setState(() {
                                _selectedType = type;
                                if (_visibleProperties.isNotEmpty) {
                                  _selectedPropertyId =
                                      _visibleProperties.first.id;
                                }
                              });
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                if (_showRoute && selected != null) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: _RouteEtaBanner(
                      property: selected,
                      distanceKm:
                          widget.appState.distanceFromUserKm(selected),
                      onClose: () => setState(() => _showRoute = false),
                    ),
                  ),
                ],
                const Spacer(),
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16, bottom: 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FloatingActionButton.small(
                          heroTag: 'map_route_toggle',
                          backgroundColor:
                              _showRoute ? AppColors.accent : AppColors.surface,
                          foregroundColor:
                              _showRoute ? Colors.white : AppColors.primary,
                          tooltip: 'Toggle Route Preview',
                          onPressed: () =>
                              setState(() => _showRoute = !_showRoute),
                          child: const Icon(Icons.alt_route_rounded),
                        ),
                        const SizedBox(height: 8),
                        FloatingActionButton.small(
                          heroTag: 'map_fit_all',
                          backgroundColor: AppColors.surface,
                          foregroundColor: AppColors.primary,
                          tooltip: 'Fit All Properties',
                          onPressed: _fitAllProperties,
                          child: const Icon(Icons.center_focus_strong_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
                if (properties.isNotEmpty)
                  SizedBox(
                    height: 168,
                    child: PageView.builder(
                      controller: _cardController,
                      itemCount: properties.length,
                      onPageChanged: (index) {
                        _selectProperty(properties[index]);
                      },
                      itemBuilder: (context, index) {
                        final property = properties[index];
                        final distanceKm =
                            widget.appState.distanceFromUserKm(property);
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(6, 0, 6, 14),
                          child: _MapPropertyDeckCard(
                            property: property,
                            distanceKm: distanceKm,
                            isSelected: selected?.id == property.id,
                            onTapDetails: () =>
                                widget.onSelectProperty(property),
                            onTapDirections: () => _launchDirections(property),
                            onTapRoutePreview: () {
                              setState(() {
                                _selectedPropertyId = property.id;
                                _showRoute = true;
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapFilterPill extends StatelessWidget {
  const _MapFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      elevation: 2,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteEtaBanner extends StatelessWidget {
  const _RouteEtaBanner({
    required this.property,
    required this.distanceKm,
    required this.onClose,
  });

  final Property property;
  final double distanceKm;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final driveMin = DirectionsService.estimatedDriveMinutes(distanceKm);
    final walkMin = DirectionsService.estimatedWalkMinutes(distanceKm);

    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(14),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.directions_car_rounded,
                color: AppColors.accentLight, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Route to ${property.neighborhood}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${distanceKm.toStringAsFixed(1)} km · $driveMin min drive · $walkMin min walk',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close_rounded,
                  color: Colors.white70, size: 18),
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPropertyDeckCard extends StatelessWidget {
  const _MapPropertyDeckCard({
    required this.property,
    required this.distanceKm,
    required this.isSelected,
    required this.onTapDetails,
    required this.onTapDirections,
    required this.onTapRoutePreview,
  });

  final Property property;
  final double distanceKm;
  final bool isSelected;
  final VoidCallback onTapDetails;
  final VoidCallback onTapDirections;
  final VoidCallback onTapRoutePreview;

  @override
  Widget build(BuildContext context) {
    final driveMin = DirectionsService.estimatedDriveMinutes(distanceKm);

    return Material(
      color: AppColors.surface,
      elevation: isSelected ? 6 : 2,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTapDetails,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? AppColors.accent : AppColors.border,
              width: isSelected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 106,
                height: double.infinity,
                child: PropertyImage(
                  imageUrl: property.imageUrls.first,
                  title: property.title,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '\$${property.monthlyRent}/mo',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        const Spacer(),
                        const Icon(Icons.star_rounded,
                            size: 14, color: AppColors.amber),
                        const SizedBox(width: 2),
                        Text(
                          property.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      property.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${property.neighborhood} · ${distanceKm.toStringAsFixed(1)} km ($driveMin min)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: onTapDirections,
                            icon: const Icon(Icons.directions_rounded, size: 15),
                            label: const Text('Directions'),
                            style: OutlinedButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 6),
                              textStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                              foregroundColor: AppColors.accent,
                              side: const BorderSide(color: AppColors.accent),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Preview Route',
                          onPressed: onTapRoutePreview,
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.surfaceMuted,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(
                            Icons.alt_route_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Interactive map canvas rendered in desktop/test environments where native
/// Google Maps platform views are unavailable. On Android and iOS, [GoogleMap]
/// from `google_maps_flutter` is used directly.
class _InteractiveMapFallbackCanvas extends StatelessWidget {
  const _InteractiveMapFallbackCanvas({
    required this.properties,
    required this.selectedProperty,
    required this.userLat,
    required this.userLng,
    required this.showRoute,
    required this.onTapProperty,
  });

  final List<Property> properties;
  final Property? selectedProperty;
  final double userLat;
  final double userLng;
  final bool showRoute;
  final ValueChanged<Property> onTapProperty;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        final allLats = [userLat, ...properties.map((p) => p.latitude)];
        final allLngs = [userLng, ...properties.map((p) => p.longitude)];
        final minLat = allLats.reduce((a, b) => a < b ? a : b) - 0.012;
        final maxLat = allLats.reduce((a, b) => a > b ? a : b) + 0.012;
        final minLng = allLngs.reduce((a, b) => a < b ? a : b) - 0.012;
        final maxLng = allLngs.reduce((a, b) => a > b ? a : b) + 0.012;

        Offset project(double lat, double lng) {
          final xNorm = (lng - minLng) / (maxLng - minLng);
          final yNorm = 1.0 - (lat - minLat) / (maxLat - minLat);
          return Offset(
            40 + xNorm * (width - 80),
            120 + yNorm * (height - 320),
          );
        }

        final userOffset = project(userLat, userLng);
        final routeOffsets = <Offset>[];
        if (showRoute && selectedProperty != null) {
          final routePts = DirectionsService.buildPreviewRoutePoints(
            origin: LatLng(userLat, userLng),
            destination: LatLng(
              selectedProperty!.latitude,
              selectedProperty!.longitude,
            ),
          );
          for (final pt in routePts) {
            routeOffsets.add(project(pt.latitude, pt.longitude));
          }
        }

        return Container(
          color: const Color(0xFFEAF0F6),
          child: Stack(
            children: [
              CustomPaint(
                size: Size(width, height),
                painter: _MapGridPainter(routePoints: routeOffsets),
              ),
              Positioned(
                left: userOffset.dx - 10,
                top: userOffset.dy - 10,
                child: Tooltip(
                  message: 'Your Location',
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.blueAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blueAccent.withValues(alpha: 0.35),
                          blurRadius: 10,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ...properties.map((property) {
                final pos = project(property.latitude, property.longitude);
                final isSelected = selectedProperty?.id == property.id;
                return Positioned(
                  left: pos.dx - 34,
                  top: pos.dy - 16,
                  child: GestureDetector(
                    onTap: () => onTapProperty(property),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color:
                            isSelected ? AppColors.coral : AppColors.primary,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        '\$${property.monthlyRent}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _MapGridPainter extends CustomPainter {
  _MapGridPainter({required this.routePoints});

  final List<Offset> routePoints;

  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = 3;

    final minorPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..strokeWidth = 1.2;

    for (double x = 0; x < size.width; x += 64) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), minorPaint);
    }
    for (double y = 0; y < size.height; y += 64) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), minorPaint);
    }

    canvas.drawLine(
      Offset(0, size.height * 0.42),
      Offset(size.width, size.height * 0.36),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.48, 0),
      Offset(size.width * 0.54, size.height),
      roadPaint,
    );

    if (routePoints.length >= 2) {
      final routePaint = Paint()
        ..color = AppColors.accent
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      final path = Path()..moveTo(routePoints.first.dx, routePoints.first.dy);
      for (var i = 1; i < routePoints.length; i++) {
        path.lineTo(routePoints[i].dx, routePoints[i].dy);
      }
      canvas.drawPath(path, routePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) {
    return oldDelegate.routePoints != routePoints;
  }
}
