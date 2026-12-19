import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/property.dart';
import '../services/directions_service.dart';
import '../state/tenant_app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/property_image.dart';
import 'map_screen.dart';
import 'owner_contact_screen.dart';

class PropertyDetailsScreen extends StatefulWidget {
  const PropertyDetailsScreen({
    super.key,
    required this.property,
    required this.appState,
  });

  final Property property;
  final TenantAppState appState;

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  late final PageController _galleryController;
  int _currentImageIndex = 0;

  bool get _isNativeGoogleMapsSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  void initState() {
    super.initState();
    _galleryController = PageController();
  }

  @override
  void dispose() {
    _galleryController.dispose();
    super.dispose();
  }

  void _openLightbox(int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ImageGalleryLightbox(
          imageUrls: widget.property.imageUrls,
          initialIndex: index,
          propertyTitle: widget.property.title,
        ),
      ),
    );
  }

  void _openOwnerContact() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OwnerContactScreen(
          property: widget.property,
          appState: widget.appState,
        ),
      ),
    );
  }

  void _openInAppMapWithRoute() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MapScreen(
          appState: widget.appState,
          initialProperty: widget.property,
          showRouteInitially: true,
          onSelectProperty: (p) {
            if (p.id == widget.property.id) return;
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => PropertyDetailsScreen(
                  property: p,
                  appState: widget.appState,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _launchExternalDirections() async {
    final p = widget.property;
    final ok = await DirectionsService.openGoogleMapsDirections(
      destinationLat: p.latitude,
      destinationLng: p.longitude,
      originLat: widget.appState.userLatitude,
      originLng: widget.appState.userLongitude,
    );
    if (!ok && mounted) {
      _openInAppMapWithRoute();
    }
  }

  @override
  Widget build(BuildContext context) {
    final property = widget.property;
    final distanceKm = widget.appState.distanceFromUserKm(property);
    final driveMin = DirectionsService.estimatedDriveMinutes(distanceKm);
    final walkMin = DirectionsService.estimatedWalkMinutes(distanceKm);

    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        final isFavorite = widget.appState.isFavorite(property.id);

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 310,
                      child: Stack(
                        children: [
                          PageView.builder(
                            controller: _galleryController,
                            itemCount: property.imageUrls.length,
                            onPageChanged: (index) {
                              setState(() => _currentImageIndex = index);
                            },
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () => _openLightbox(index),
                                child: PropertyImage(
                                  imageUrl: property.imageUrls[index],
                                  title: property.title,
                                ),
                              );
                            },
                          ),
                          SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: Row(
                                children: [
                                  _CircleOverlayButton(
                                    icon: Icons.arrow_back_rounded,
                                    tooltip: 'Back',
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                  ),
                                  const Spacer(),
                                  _CircleOverlayButton(
                                    icon: Icons.share_outlined,
                                    tooltip: 'Copy Address',
                                    onPressed: () {
                                      Clipboard.setData(
                                        ClipboardData(
                                          text:
                                              '${property.title} - ${property.fullAddress}',
                                        ),
                                      );
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              'Listing address copied to clipboard'),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  _CircleOverlayButton(
                                    icon: isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    iconColor: isFavorite
                                        ? AppColors.coral
                                        : AppColors.primary,
                                    tooltip: 'Favorite',
                                    onPressed: () => widget.appState
                                        .toggleFavorite(property.id),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 14,
                            right: 16,
                            child: GestureDetector(
                              onTap: () => _openLightbox(_currentImageIndex),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.68),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.fullscreen_rounded,
                                      size: 15,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${_currentImageIndex + 1} / ${property.imageUrls.length}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (property.imageUrls.length > 1)
                      SizedBox(
                        height: 68,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                          itemCount: property.imageUrls.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final selected = index == _currentImageIndex;
                            return GestureDetector(
                              onTap: () {
                                _galleryController.animateToPage(
                                  index,
                                  duration: const Duration(milliseconds: 250),
                                  curve: Curves.easeOut,
                                );
                              },
                              child: Container(
                                width: 74,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.accent
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: PropertyImage(
                                  imageUrl: property.imageUrls[index],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.successLight,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  property.availableFrom,
                                  style: const TextStyle(
                                    color: AppColors.success,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceMuted,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  property.type.label,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              const Icon(
                                Icons.star_rounded,
                                size: 18,
                                color: AppColors.amber,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${property.rating.toStringAsFixed(1)} (${property.reviewCount})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            property.title,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  property.fullAddress,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _DetailStat(
                                  icon: Icons.bed_outlined,
                                  value: property.bedroomLabel,
                                  label: 'Rooms',
                                ),
                                _DetailStat(
                                  icon: Icons.bathtub_outlined,
                                  value: property.formattedBathrooms,
                                  label: 'Baths',
                                ),
                                _DetailStat(
                                  icon: Icons.square_foot_rounded,
                                  value: '${property.areaSqFt}',
                                  label: 'Sq Ft',
                                ),
                                _DetailStat(
                                  icon: Icons.layers_outlined,
                                  value: property.hasParking ? 'Yes' : 'Street',
                                  label: 'Parking',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _HighlightChip(
                                icon: Icons.info_outline_rounded,
                                label: property.floorInfo,
                              ),
                              if (property.isPetFriendly)
                                const _HighlightChip(
                                  icon: Icons.pets_rounded,
                                  label: 'Pet Friendly',
                                ),
                              if (property.isFurnished)
                                const _HighlightChip(
                                  icon: Icons.chair_outlined,
                                  label: 'Furnished',
                                ),
                              _HighlightChip(
                                icon: Icons.savings_outlined,
                                label:
                                    'Deposit \$${property.securityDeposit}',
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'About This Property',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            property.description,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.55,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'Amenities',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: property.amenities.map((amenity) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _amenityIcon(amenity),
                                      size: 16,
                                      color: AppColors.accent,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      amenity,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'Location & Directions',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${distanceKm.toStringAsFixed(1)} km from city center · $driveMin min drive · $walkMin min walk',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              height: 175,
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: _isNativeGoogleMapsSupported
                                  ? GoogleMap(
                                      initialCameraPosition: CameraPosition(
                                        target: LatLng(
                                          property.latitude,
                                          property.longitude,
                                        ),
                                        zoom: 14.5,
                                      ),
                                      markers: {
                                        Marker(
                                          markerId: MarkerId(property.id),
                                          position: LatLng(
                                            property.latitude,
                                            property.longitude,
                                          ),
                                        ),
                                      },
                                      liteModeEnabled: true,
                                      zoomControlsEnabled: false,
                                      mapToolbarEnabled: false,
                                      onTap: (_) => _openInAppMapWithRoute(),
                                    )
                                  : InkWell(
                                      onTap: _openInAppMapWithRoute,
                                      child: Container(
                                        width: double.infinity,
                                        color: const Color(0xFFEAF0F6),
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.location_on_rounded,
                                              color: AppColors.coral,
                                              size: 38,
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              property.fullAddress,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            const Text(
                                              'Tap to preview route on interactive map',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: AppColors.accent,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _openInAppMapWithRoute,
                                  icon: const Icon(Icons.alt_route_rounded,
                                      size: 18),
                                  label: const Text('In-App Route'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _launchExternalDirections,
                                  icon: const Icon(Icons.directions_rounded,
                                      size: 18),
                                  label: const Text('Google Maps'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (property.nearbyHighlights.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            ...property.nearbyHighlights.map((item) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.directions_walk_rounded,
                                      size: 16,
                                      color: AppColors.accent,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        item,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                          const SizedBox(height: 22),
                          const Text(
                            'Property Owner',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Card(
                            child: InkWell(
                              onTap: _openOwnerContact,
                              borderRadius: BorderRadius.circular(18),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 26,
                                      backgroundColor: AppColors.accentLight,
                                      backgroundImage: NetworkImage(
                                        property.owner.avatarUrl,
                                      ),
                                      onBackgroundImageError: (_, __) {},
                                      child: Text(
                                        property.owner.initials,
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  property.owner.name,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                ),
                                              ),
                                              if (property.owner.isVerified) ...[
                                                const SizedBox(width: 4),
                                                const Icon(
                                                  Icons.verified_rounded,
                                                  size: 16,
                                                  color: AppColors.accent,
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            property.owner.responseTime,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.textSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '\$${property.monthlyRent}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const Text(
                        'per month',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  IconButton.outlined(
                    tooltip: 'Directions',
                    onPressed: _launchExternalDirections,
                    style: IconButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.all(13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(
                      Icons.directions_rounded,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _openOwnerContact,
                      icon: const Icon(Icons.chat_bubble_outline_rounded,
                          size: 18),
                      label: const Text('Contact Owner'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static IconData _amenityIcon(String amenity) {
    final lower = amenity.toLowerCase();
    if (lower.contains('wi-fi')) return Icons.wifi_rounded;
    if (lower.contains('ac')) return Icons.ac_unit_rounded;
    if (lower.contains('laundry')) return Icons.local_laundry_service_outlined;
    if (lower.contains('balcony')) return Icons.balcony_outlined;
    if (lower.contains('gym')) return Icons.fitness_center_rounded;
    if (lower.contains('pool')) return Icons.pool_rounded;
    if (lower.contains('lock')) return Icons.lock_outline_rounded;
    if (lower.contains('dishwasher')) return Icons.kitchen_outlined;
    if (lower.contains('ev')) return Icons.ev_station_rounded;
    if (lower.contains('workspace')) return Icons.desk_rounded;
    return Icons.check_circle_outline_rounded;
  }
}

class _CircleOverlayButton extends StatelessWidget {
  const _CircleOverlayButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconColor = AppColors.primary,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 2,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: iconColor, size: 21),
      ),
    );
  }
}

class _DetailStat extends StatelessWidget {
  const _DetailStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.accent),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _HighlightChip extends StatelessWidget {
  const _HighlightChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.accentLight.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.accent),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
