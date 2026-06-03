import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/app_colors.dart';

// Operator Tabs
import 'operator/tabs/operator_home_tab.dart';
import 'operator/tabs/operator_submit_tab.dart';
import 'operator/offline_queue_screen.dart'; // We can reuse this as a tab

// Block Tabs
import 'block/tabs/block_dashboard_tab.dart';
import 'block/tabs/block_map_tab.dart';
import 'block/tabs/block_village_tab.dart';

// District Tabs
import 'district/tabs/district_dashboard_tab.dart';
import 'district/tabs/district_map_tab.dart';
import 'district/tabs/district_block_tab.dart';

// State Tabs
import 'state_admin/tabs/state_dashboard_tab.dart';
import 'state_admin/tabs/state_map_tab.dart';
import 'state_admin/tabs/state_district_tab.dart';

// Common
import 'profile/profile_screen.dart';

class MainScaffold extends ConsumerStatefulWidget {
  const MainScaffold({super.key});

  @override
  ConsumerState<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends ConsumerState<MainScaffold> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final tabs = _getTabsForRole(user.role);
    final navItems = _getNavItemsForRole(user.role);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: tabs,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) {
          setState(() {
            _currentIndex = idx;
          });
        },
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primary.withOpacity(0.15),
        destinations: navItems,
      ),
    );
  }

  List<Widget> _getTabsForRole(UserRole role) {
    switch (role) {
      case UserRole.fieldOperator:
        return const [
          OperatorHomeTab(),
          OperatorSubmitTab(),
          OfflineQueueScreen(),
          ProfileScreen(),
        ];
      case UserRole.blockOfficer:
        return const [
          BlockDashboardTab(),
          BlockMapTab(),
          BlockVillageTab(),
          ProfileScreen(),
        ];
      case UserRole.districtOfficer:
        return const [
          DistrictDashboardTab(),
          DistrictMapTab(),
          DistrictBlockTab(),
          ProfileScreen(),
        ];
      case UserRole.stateAdmin:
        return const [
          StateDashboardTab(),
          StateMapTab(),
          StateDistrictTab(),
          ProfileScreen(),
        ];
    }
  }

  List<NavigationDestination> _getNavItemsForRole(UserRole role) {
    switch (role) {
      case UserRole.fieldOperator:
        return const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.my_location), selectedIcon: Icon(Icons.my_location), label: 'Submit'),
          NavigationDestination(icon: Icon(Icons.cloud_sync_outlined), selectedIcon: Icon(Icons.cloud_sync), label: 'Queue'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ];
      case UserRole.blockOfficer:
        return const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'GIS Map'),
          NavigationDestination(icon: Icon(Icons.holiday_village_outlined), selectedIcon: Icon(Icons.holiday_village), label: 'Villages'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ];
      case UserRole.districtOfficer:
        return const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'GIS Map'),
          NavigationDestination(icon: Icon(Icons.domain_outlined), selectedIcon: Icon(Icons.domain), label: 'Blocks'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ];
      case UserRole.stateAdmin:
        return const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'GIS Map'),
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'Districts'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ];
    }
  }
}
