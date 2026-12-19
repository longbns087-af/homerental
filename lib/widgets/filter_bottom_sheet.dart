import 'package:flutter/material.dart';

import '../data/mock_properties.dart';
import '../models/property.dart';
import '../theme/app_theme.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({
    super.key,
    required this.initialFilter,
    required this.allProperties,
    required this.onApply,
  });

  final PropertyFilter initialFilter;
  final List<Property> allProperties;
  final ValueChanged<PropertyFilter> onApply;

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late PropertyFilter _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialFilter;
  }

  int get _matchingCount => _draft.apply(widget.allProperties).length;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  children: [
                    const Text(
                      'Filter Properties',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _draft = PropertyFilter(query: _draft.query);
                        });
                      },
                      child: const Text(
                        'Reset',
                        style: TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    _sectionTitle('Sort By'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: PropertySortOption.values.map((option) {
                        final selected = _draft.sortBy == option;
                        return ChoiceChip(
                          label: Text(option.label),
                          selected: selected,
                          showCheckmark: false,
                          labelStyle: TextStyle(
                            color:
                                selected ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          onSelected: (_) {
                            setState(() {
                              _draft = _draft.copyWith(sortBy: option);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    _sectionTitle('Property Type'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: PropertyType.values.map((type) {
                        final selected = _draft.selectedTypes.contains(type);
                        return FilterChip(
                          label: Text(type.label),
                          selected: selected,
                          selectedColor: AppColors.primary,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color:
                                selected ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (isSelected) {
                            final updated =
                                Set<PropertyType>.from(_draft.selectedTypes);
                            if (isSelected) {
                              updated.add(type);
                            } else {
                              updated.remove(type);
                            }
                            setState(() {
                              _draft = _draft.copyWith(selectedTypes: updated);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _sectionTitle('Monthly Rent'),
                        Text(
                          '\$${_draft.minPrice.round()} – \$${_draft.maxPrice.round()}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                    RangeSlider(
                      values: RangeValues(_draft.minPrice, _draft.maxPrice),
                      min: PropertyFilter.defaultMinPrice,
                      max: PropertyFilter.defaultMaxPrice,
                      divisions: 52,
                      activeColor: AppColors.accent,
                      inactiveColor: AppColors.border,
                      labels: RangeLabels(
                        '\$${_draft.minPrice.round()}',
                        '\$${_draft.maxPrice.round()}',
                      ),
                      onChanged: (values) {
                        setState(() {
                          _draft = _draft.copyWith(
                            minPrice: values.start,
                            maxPrice: values.end,
                          );
                        });
                      },
                    ),
                    const SizedBox(height: 18),
                    _sectionTitle('Minimum Bedrooms'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [null, 1, 2, 3, 4].map((beds) {
                        final selected = _draft.minBedrooms == beds;
                        return ChoiceChip(
                          label: Text(beds == null ? 'Any' : '$beds+'),
                          selected: selected,
                          showCheckmark: false,
                          labelStyle: TextStyle(
                            color:
                                selected ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) {
                            setState(() {
                              _draft = beds == null
                                  ? _draft.copyWith(clearMinBedrooms: true)
                                  : _draft.copyWith(minBedrooms: beds);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    _sectionTitle('Minimum Bathrooms'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [null, 1, 2, 3].map((baths) {
                        final selected = _draft.minBathrooms == baths;
                        return ChoiceChip(
                          label: Text(baths == null ? 'Any' : '$baths+'),
                          selected: selected,
                          showCheckmark: false,
                          labelStyle: TextStyle(
                            color:
                                selected ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) {
                            setState(() {
                              _draft = baths == null
                                  ? _draft.copyWith(clearMinBathrooms: true)
                                  : _draft.copyWith(minBathrooms: baths);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    _sectionTitle('Key Preferences'),
                    const SizedBox(height: 6),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Pet Friendly',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('Cats & dogs welcome'),
                      value: _draft.petFriendlyOnly,
                      activeThumbColor: AppColors.accent,
                      onChanged: (val) => setState(
                        () => _draft = _draft.copyWith(petFriendlyOnly: val),
                      ),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Furnished Only',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('Move-in ready furniture'),
                      value: _draft.furnishedOnly,
                      activeThumbColor: AppColors.accent,
                      onChanged: (val) => setState(
                        () => _draft = _draft.copyWith(furnishedOnly: val),
                      ),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Dedicated Parking',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('Garage or reserved spot'),
                      value: _draft.parkingOnly,
                      activeThumbColor: AppColors.accent,
                      onChanged: (val) => setState(
                        () => _draft = _draft.copyWith(parkingOnly: val),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _sectionTitle('Amenities'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          MockPropertiesData.allAmenityOptions.map((amenity) {
                        final selected =
                            _draft.requiredAmenities.contains(amenity);
                        return FilterChip(
                          label: Text(amenity),
                          selected: selected,
                          selectedColor: AppColors.accent,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color:
                                selected ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                          onSelected: (isSelected) {
                            final updated =
                                Set<String>.from(_draft.requiredAmenities);
                            if (isSelected) {
                              updated.add(amenity);
                            } else {
                              updated.remove(amenity);
                            }
                            setState(() {
                              _draft =
                                  _draft.copyWith(requiredAmenities: updated);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        widget.onApply(_draft);
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        'Show $_matchingCount ${_matchingCount == 1 ? 'Property' : 'Properties'}',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}
