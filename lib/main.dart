import 'package:flutter/material.dart';

import 'models/property.dart';
import 'screens/home_screen.dart';
import 'screens/map_screen.dart';
import 'screens/property_details_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/search_filter_screen.dart';
import 'state/tenant_app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const TenantPropertyApp());
}

class TenantPropertyApp extends StatefulWidget {
  const TenantPropertyApp({super.key, this.appState});

  final TenantAppState? appState;

  @override
  State<TenantPropertyApp> createState() => _TenantPropertyAppState();
}

class _TenantPropertyAppState extends State<TenantPropertyApp> {
  late final TenantAppState _appState;

  @override
  void initState() {
    super.initState();
    _appState = widget.appState ?? TenantAppState();
  }

  @override
  void dispose() {
    if (widget.appState == null) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Home and Room Rental',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: TenantMainShell(appState: _appState),
    );
  }
}

class TenantMainShell extends StatefulWidget {
  const TenantMainShell({super.key, required this.appState});

  final TenantAppState appState;

  @override
  State<TenantMainShell> createState() => _TenantMainShellState();
}

class _TenantMainShellState extends State<TenantMainShell> {
  int _currentTabIndex = 0;
  Property? _focusedMapProperty;
  bool _showMapRoute = false;

  void _openPropertyDetails(Property property) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PropertyDetailsScreen(
          property: property,
          appState: widget.appState,
        ),
      ),
    );
  }

  void _openSearchTab() {
    setState(() => _currentTabIndex = 1);
  }

  void _openMapForProperty(Property? property) {
    setState(() {
      _focusedMapProperty = property;
      _showMapRoute = property != null;
      _currentTabIndex = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        final savedCount = widget.appState.favoriteProperties.length;

        return Scaffold(
          body: IndexedStack(
            index: _currentTabIndex,
            children: [
              HomeScreen(
                appState: widget.appState,
                onSelectProperty: _openPropertyDetails,
                onOpenSearchTab: _openSearchTab,
                onOpenMapForProperty: _openMapForProperty,
              ),
              SearchFilterScreen(
                appState: widget.appState,
                onSelectProperty: _openPropertyDetails,
                onOpenMapForProperty: _openMapForProperty,
              ),
              MapScreen(
                appState: widget.appState,
                initialProperty: _focusedMapProperty,
                showRouteInitially: _showMapRoute,
                onSelectProperty: _openPropertyDetails,
              ),
              SavedScreen(
                appState: widget.appState,
                onSelectProperty: _openPropertyDetails,
                onOpenMapForProperty: _openMapForProperty,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentTabIndex,
            onDestinationSelected: (index) {
              setState(() {
                _currentTabIndex = index;
                if (index != 2) {
                  _showMapRoute = false;
                }
              });
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.search_rounded),
                selectedIcon: Icon(Icons.search_rounded),
                label: 'Search',
              ),
              const NavigationDestination(
                icon: Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map_rounded),
                label: 'Map',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: savedCount > 0,
                  label: Text('$savedCount'),
                  backgroundColor: AppColors.coral,
                  child: const Icon(Icons.favorite_border_rounded),
                ),
                selectedIcon: const Icon(Icons.favorite_rounded),
                label: 'Saved',
              ),
            ],
          ),
        );
      },
    );
  }
}
