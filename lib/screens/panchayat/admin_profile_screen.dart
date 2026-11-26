import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../models/resident_user.dart';
import '../../widgets/headers/admin_header.dart';
import '../../widgets/navigation/admin_bottom_nav.dart';
import '../resident/resident_profile_screen.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final community = data.community!;
    return Scaffold(
      appBar: const AdminHeader(),
      bottomNavigationBar: const AdminBottomNav(currentTab: AdminTab.profile),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Administrator profile', style: AppTypography.headlineLg()),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.admin_panel_settings_outlined,
                  color: AppColors.primary,
                ),
                title: Text(data.user!.name),
                subtitle: const Text('Demo Panchayat administrator'),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.account_balance_outlined),
                    title: Text(community.name),
                    subtitle: Text(community.location),
                  ),
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: const Text('Villages served'),
                    subtitle: Text(community.villages.values.join(', ')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              icon: const Icon(Icons.swap_horiz),
              label: const Text('Switch to resident sign-in'),
              onPressed: () =>
                  endDemoSession(context, switchRole: UserRole.resident),
            ),
            TextButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
              onPressed: () => endDemoSession(context),
            ),
          ],
        ),
      ),
    );
  }
}
