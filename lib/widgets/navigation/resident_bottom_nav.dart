import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import 'civic_bottom_nav.dart';

enum ResidentTab { home, categories, notifications, profile }

class ResidentBottomNav extends StatelessWidget {
  final ResidentTab? currentTab;
  final Future<bool> Function()? beforeNavigate;
  const ResidentBottomNav({super.key, this.currentTab, this.beforeNavigate});

  @override
  Widget build(BuildContext context) => CivicBottomNav(
    selected: currentTab?.index ?? -1,
    beforeNavigate: beforeNavigate,
    destinations: const [
      (
        label: 'Home',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
        route: AppRoutes.residentHome,
      ),
      (
        label: 'Categories',
        icon: Icons.grid_view,
        selectedIcon: Icons.grid_view,
        route: AppRoutes.noticeCategories,
      ),
      (
        label: 'Notifications',
        icon: Icons.notifications_outlined,
        selectedIcon: Icons.notifications,
        route: AppRoutes.notifications,
      ),
      (
        label: 'Profile',
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
        route: AppRoutes.residentProfile,
      ),
    ],
  );
}
