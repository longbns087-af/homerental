import 'package:flutter/material.dart';

import '../models/property.dart';
import '../state/tenant_app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/property_card.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({
    super.key,
    required this.appState,
    required this.onSelectProperty,
    required this.onOpenMapForProperty,
  });

  final TenantAppState appState;
  final ValueChanged<Property> onSelectProperty;
  final ValueChanged<Property> onOpenMapForProperty;

  @override
  State<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  late final TextEditingController _searchController;

  static const List<String> _quickNeighborhoods = [
    'Downtown',
    'Zilker',
    'South Congress',
    'Mueller',
    'Barton Hills',
    'Clarksville',
  ];

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: widget.appState.filter.query);
  }

  @override
  void didUpdateWidget(covariant SearchFilterScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_searchController.text != widget.appState.filter.query) {
      _searchController.text = widget.appState.filter.query;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFilterModal() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FilterBottomSheet(
        initialFilter: widget.appState.filter,
        allProperties: widget.appState.availableProperties,
        onApply: widget.appState.updateFilter,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = widget.appState.filter;
    final results = widget.appState.filteredProperties;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search & Filter'),
        actions: [
          if (filter.hasActiveFilters)
            TextButton(
              onPressed: () {
                _searchController.clear();
                widget.appState.resetFilter();
              },
              child: const Text(
                'Clear All',
                style: TextStyle(
                  color: AppColors.coral,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: widget.appState.updateSearchQuery,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search area, street, title, amenity...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.accent,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                widget.appState.updateSearchQuery('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Badge(
                  isLabelVisible: filter.activeFilterCount > 0,
                  label: Text('${filter.activeFilterCount}'),
                  backgroundColor: AppColors.accent,
                  child: SizedBox(
                    height: 50,
                    width: 50,
                    child: Material(
                      color: filter.activeFilterCount > 0
                          ? AppColors.primary
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: _openFilterModal,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Icon(
                            Icons.tune_rounded,
                            color: filter.activeFilterCount > 0
                                ? Colors.white
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _quickNeighborhoods.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final area = _quickNeighborhoods[index];
                final isSelected =
                    filter.query.toLowerCase() == area.toLowerCase();
                return ActionChip(
                  label: Text(area),
                  backgroundColor:
                      isSelected ? AppColors.accentLight : AppColors.surface,
                  side: BorderSide(
                    color: isSelected ? AppColors.accent : AppColors.border,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color:
                        isSelected ? AppColors.accent : AppColors.textSecondary,
                  ),
                  onPressed: () {
                    final next = isSelected ? '' : area;
                    _searchController.text = next;
                    widget.appState.updateSearchQuery(next);
                  },
                );
              },
            ),
          ),
          if (filter.activeFilterCount > 0) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: _buildActiveFilterChips(filter),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Row(
              children: [
                Text(
                  '${results.length} ${results.length == 1 ? 'Property' : 'Properties'} Found',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: _openFilterModal,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.swap_vert_rounded,
                          size: 16,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          filter.sortBy.label,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? _EmptySearchState(
                    onReset: () {
                      _searchController.clear();
                      widget.appState.resetFilter();
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final property = results[index];
                      return PropertyCard(
                        property: property,
                        isFavorite: widget.appState.isFavorite(property.id),
                        distanceKm: widget.appState.distanceFromUserKm(property),
                        onTap: () => widget.onSelectProperty(property),
                        onToggleFavorite: () =>
                            widget.appState.toggleFavorite(property.id),
                        onMapTap: () => widget.onOpenMapForProperty(property),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActiveFilterChips(PropertyFilter filter) {
    final chips = <Widget>[];

    void addChip(String label, VoidCallback onDeleted) {
      chips.add(
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: InputChip(
            label: Text(label),
            labelStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
            backgroundColor: AppColors.surfaceMuted,
            deleteIconColor: AppColors.textSecondary,
            onDeleted: onDeleted,
            visualDensity: VisualDensity.compact,
          ),
        ),
      );
    }

    for (final type in filter.selectedTypes) {
      addChip(type.label, () {
        final next = Set<PropertyType>.from(filter.selectedTypes)..remove(type);
        widget.appState.updateFilter(filter.copyWith(selectedTypes: next));
      });
    }

    if (filter.minPrice > PropertyFilter.defaultMinPrice ||
        filter.maxPrice < PropertyFilter.defaultMaxPrice) {
      addChip(
        '\$${filter.minPrice.round()}–\$${filter.maxPrice.round()}',
        () => widget.appState.updateFilter(
          filter.copyWith(
            minPrice: PropertyFilter.defaultMinPrice,
            maxPrice: PropertyFilter.defaultMaxPrice,
          ),
        ),
      );
    }

    if (filter.minBedrooms != null) {
      addChip(
        '${filter.minBedrooms}+ Beds',
        () => widget.appState.updateFilter(
          filter.copyWith(clearMinBedrooms: true),
        ),
      );
    }

    if (filter.minBathrooms != null) {
      addChip(
        '${filter.minBathrooms}+ Baths',
        () => widget.appState.updateFilter(
          filter.copyWith(clearMinBathrooms: true),
        ),
      );
    }

    if (filter.petFriendlyOnly) {
      addChip(
        'Pet Friendly',
        () => widget.appState.updateFilter(
          filter.copyWith(petFriendlyOnly: false),
        ),
      );
    }

    if (filter.furnishedOnly) {
      addChip(
        'Furnished',
        () => widget.appState.updateFilter(
          filter.copyWith(furnishedOnly: false),
        ),
      );
    }

    if (filter.parkingOnly) {
      addChip(
        'Parking',
        () => widget.appState.updateFilter(
          filter.copyWith(parkingOnly: false),
        ),
      );
    }

    for (final amenity in filter.requiredAmenities) {
      addChip(amenity, () {
        final next = Set<String>.from(filter.requiredAmenities)
          ..remove(amenity);
        widget.appState.updateFilter(
          filter.copyWith(requiredAmenities: next),
        );
      });
    }

    return chips;
  }
}

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: AppColors.surfaceMuted,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 40,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Matching Properties',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try widening your price range, clearing a few amenities, or searching another neighborhood.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onReset,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reset All Filters'),
            ),
          ],
        ),
      ),
    );
  }
}
