import 'owner.dart';

enum PropertyType {
  apartment('Apartment'),
  house('House'),
  villa('Villa'),
  studio('Studio'),
  townhouse('Townhouse');

  final String label;
  const PropertyType(this.label);
}

enum PropertySortOption {
  recommended('Recommended'),
  priceLowToHigh('Price: Low to High'),
  priceHighToLow('Price: High to Low'),
  topRated('Top Rated'),
  largestArea('Largest Space');

  final String label;
  const PropertySortOption(this.label);
}

class Property {
  final String id;
  final String title;
  final PropertyType type;
  final int monthlyRent;
  final int securityDeposit;
  final String address;
  final String neighborhood;
  final String city;
  final double latitude;
  final double longitude;
  final int bedrooms;
  final double bathrooms;
  final int areaSqFt;
  final String floorInfo;
  final String description;
  final List<String> imageUrls;
  final List<String> amenities;
  final List<String> nearbyHighlights;
  final bool isAvailable;
  final bool isFeatured;
  final bool isPetFriendly;
  final bool isFurnished;
  final bool hasParking;
  final double rating;
  final int reviewCount;
  final String availableFrom;
  final PropertyOwner owner;

  const Property({
    required this.id,
    required this.title,
    required this.type,
    required this.monthlyRent,
    required this.securityDeposit,
    required this.address,
    required this.neighborhood,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.bedrooms,
    required this.bathrooms,
    required this.areaSqFt,
    required this.floorInfo,
    required this.description,
    required this.imageUrls,
    required this.amenities,
    required this.nearbyHighlights,
    required this.isAvailable,
    required this.isFeatured,
    required this.isPetFriendly,
    required this.isFurnished,
    required this.hasParking,
    required this.rating,
    required this.reviewCount,
    required this.availableFrom,
    required this.owner,
  });

  String get fullAddress => '$address, $neighborhood, $city';

  String get formattedBathrooms {
    if (bathrooms == bathrooms.roundToDouble()) {
      return bathrooms.toInt().toString();
    }
    return bathrooms.toString();
  }

  String get bedroomLabel => bedrooms == 0 ? 'Studio' : '$bedrooms Bed';
}

class PropertyFilter {
  final String query;
  final Set<PropertyType> selectedTypes;
  final double minPrice;
  final double maxPrice;
  final int? minBedrooms;
  final int? minBathrooms;
  final bool petFriendlyOnly;
  final bool furnishedOnly;
  final bool parkingOnly;
  final Set<String> requiredAmenities;
  final PropertySortOption sortBy;

  const PropertyFilter({
    this.query = '',
    this.selectedTypes = const {},
    this.minPrice = 800,
    this.maxPrice = 6000,
    this.minBedrooms,
    this.minBathrooms,
    this.petFriendlyOnly = false,
    this.furnishedOnly = false,
    this.parkingOnly = false,
    this.requiredAmenities = const {},
    this.sortBy = PropertySortOption.recommended,
  });

  static const double defaultMinPrice = 800;
  static const double defaultMaxPrice = 6000;

  bool get hasActiveFilters {
    return query.trim().isNotEmpty ||
        selectedTypes.isNotEmpty ||
        minPrice > defaultMinPrice ||
        maxPrice < defaultMaxPrice ||
        minBedrooms != null ||
        minBathrooms != null ||
        petFriendlyOnly ||
        furnishedOnly ||
        parkingOnly ||
        requiredAmenities.isNotEmpty ||
        sortBy != PropertySortOption.recommended;
  }

  int get activeFilterCount {
    var count = 0;
    if (selectedTypes.isNotEmpty) count++;
    if (minPrice > defaultMinPrice || maxPrice < defaultMaxPrice) count++;
    if (minBedrooms != null) count++;
    if (minBathrooms != null) count++;
    if (petFriendlyOnly) count++;
    if (furnishedOnly) count++;
    if (parkingOnly) count++;
    count += requiredAmenities.length;
    if (sortBy != PropertySortOption.recommended) count++;
    return count;
  }

  PropertyFilter copyWith({
    String? query,
    Set<PropertyType>? selectedTypes,
    double? minPrice,
    double? maxPrice,
    int? minBedrooms,
    bool clearMinBedrooms = false,
    int? minBathrooms,
    bool clearMinBathrooms = false,
    bool? petFriendlyOnly,
    bool? furnishedOnly,
    bool? parkingOnly,
    Set<String>? requiredAmenities,
    PropertySortOption? sortBy,
  }) {
    return PropertyFilter(
      query: query ?? this.query,
      selectedTypes: selectedTypes ?? this.selectedTypes,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minBedrooms: clearMinBedrooms ? null : (minBedrooms ?? this.minBedrooms),
      minBathrooms:
          clearMinBathrooms ? null : (minBathrooms ?? this.minBathrooms),
      petFriendlyOnly: petFriendlyOnly ?? this.petFriendlyOnly,
      furnishedOnly: furnishedOnly ?? this.furnishedOnly,
      parkingOnly: parkingOnly ?? this.parkingOnly,
      requiredAmenities: requiredAmenities ?? this.requiredAmenities,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  bool matches(Property property) {
    final trimmedQuery = query.trim().toLowerCase();
    if (trimmedQuery.isNotEmpty) {
      final searchable = [
        property.title,
        property.address,
        property.neighborhood,
        property.city,
        property.type.label,
        ...property.amenities,
      ].join(' ').toLowerCase();
      if (!searchable.contains(trimmedQuery)) {
        return false;
      }
    }

    if (selectedTypes.isNotEmpty && !selectedTypes.contains(property.type)) {
      return false;
    }

    if (property.monthlyRent < minPrice || property.monthlyRent > maxPrice) {
      return false;
    }

    if (minBedrooms != null && property.bedrooms < minBedrooms!) {
      return false;
    }

    if (minBathrooms != null && property.bathrooms < minBathrooms!) {
      return false;
    }

    if (petFriendlyOnly && !property.isPetFriendly) {
      return false;
    }

    if (furnishedOnly && !property.isFurnished) {
      return false;
    }

    if (parkingOnly && !property.hasParking) {
      return false;
    }

    for (final amenity in requiredAmenities) {
      if (!property.amenities.contains(amenity)) {
        return false;
      }
    }

    return true;
  }

  List<Property> apply(List<Property> properties) {
    final results = properties.where(matches).toList();
    switch (sortBy) {
      case PropertySortOption.recommended:
        results.sort((a, b) {
          if (a.isFeatured != b.isFeatured) {
            return a.isFeatured ? -1 : 1;
          }
          return b.rating.compareTo(a.rating);
        });
      case PropertySortOption.priceLowToHigh:
        results.sort((a, b) => a.monthlyRent.compareTo(b.monthlyRent));
      case PropertySortOption.priceHighToLow:
        results.sort((a, b) => b.monthlyRent.compareTo(a.monthlyRent));
      case PropertySortOption.topRated:
        results.sort((a, b) => b.rating.compareTo(a.rating));
      case PropertySortOption.largestArea:
        results.sort((a, b) => b.areaSqFt.compareTo(a.areaSqFt));
    }
    return results;
  }
}

class TenantInquiry {
  final String id;
  final String propertyId;
  final String propertyTitle;
  final String ownerName;
  final String tenantName;
  final String tenantPhone;
  final String tenantEmail;
  final String message;
  final String? tourDateLabel;
  final String? tourTimeSlot;
  final String tourMode;
  final DateTime createdAt;

  const TenantInquiry({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.ownerName,
    required this.tenantName,
    required this.tenantPhone,
    required this.tenantEmail,
    required this.message,
    this.tourDateLabel,
    this.tourTimeSlot,
    required this.tourMode,
    required this.createdAt,
  });
}
