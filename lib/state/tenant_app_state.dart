import 'package:flutter/foundation.dart';

import '../data/mock_properties.dart';
import '../models/property.dart';
import '../services/directions_service.dart';

class TenantAppState extends ChangeNotifier {
  TenantAppState({
    List<Property>? initialProperties,
  }) : _allProperties = List<Property>.from(
          initialProperties ?? MockPropertiesData.properties,
        );

  final List<Property> _allProperties;
  final Set<String> _favoriteIds = {'prop-1', 'prop-4'};
  final List<TenantInquiry> _inquiries = [];

  PropertyFilter _filter = const PropertyFilter();
  PropertyType? _homeQuickType;

  double userLatitude = MockPropertiesData.defaultUserLat;
  double userLongitude = MockPropertiesData.defaultUserLng;
  String currentCity = MockPropertiesData.defaultCityLabel;

  List<Property> get allProperties => List.unmodifiable(_allProperties);

  List<Property> get availableProperties =>
      _allProperties.where((p) => p.isAvailable).toList();

  List<Property> get featuredProperties =>
      availableProperties.where((p) => p.isFeatured).toList();

  PropertyType? get homeQuickType => _homeQuickType;

  List<Property> get homeVisibleProperties {
    if (_homeQuickType == null) {
      return availableProperties;
    }
    return availableProperties.where((p) => p.type == _homeQuickType).toList();
  }

  PropertyFilter get filter => _filter;

  List<Property> get filteredProperties => _filter.apply(availableProperties);

  List<Property> get favoriteProperties =>
      _allProperties.where((p) => _favoriteIds.contains(p.id)).toList();

  List<TenantInquiry> get inquiries => List.unmodifiable(_inquiries);

  bool isFavorite(String propertyId) => _favoriteIds.contains(propertyId);

  void toggleFavorite(String propertyId) {
    if (_favoriteIds.contains(propertyId)) {
      _favoriteIds.remove(propertyId);
    } else {
      _favoriteIds.add(propertyId);
    }
    notifyListeners();
  }

  void setHomeQuickType(PropertyType? type) {
    if (_homeQuickType == type) return;
    _homeQuickType = type;
    notifyListeners();
  }

  void updateFilter(PropertyFilter newFilter) {
    _filter = newFilter;
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _filter = _filter.copyWith(query: query);
    notifyListeners();
  }

  void resetFilter() {
    _filter = const PropertyFilter();
    notifyListeners();
  }

  double distanceFromUserKm(Property property) {
    return DirectionsService.distanceKm(
      fromLat: userLatitude,
      fromLng: userLongitude,
      toLat: property.latitude,
      toLng: property.longitude,
    );
  }

  void submitInquiry(TenantInquiry inquiry) {
    _inquiries.insert(0, inquiry);
    notifyListeners();
  }
}
