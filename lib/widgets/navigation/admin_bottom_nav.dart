import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import 'civic_bottom_nav.dart';

enum AdminTab { dashboard, notices, create, profile }

class AdminBottomNav extends StatelessWidget {
  final AdminTab currentTab;
  final Future<bool> Function()? beforeNavigate;
  const AdminBottomNav({
    super.key,
    required this.currentTab,
    this.beforeNavigate,
  });

  @override
  Widget build(BuildContext context) => CivicBottomNav(
    selected: currentTab.index,
    beforeNavigate: beforeNavigate,
    destinations: const [
      (
        label: 'Dashboard',
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard,
        route: AppRoutes.panchayatDashboard,
      ),
      (
        label: 'Notices',
        icon: Icons.article_outlined,
        selectedIcon: Icons.article,
        route: AppRoutes.manageNotices,
      ),
      (
        label: 'Create',
        icon: Icons.add_circle_outline,
        selectedIcon: Icons.add_circle,
        route: AppRoutes.createNotice,
      ),
      (
        label: 'Profile',
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
        route: AppRoutes.adminProfile,
      ),
    ],
  );
}
