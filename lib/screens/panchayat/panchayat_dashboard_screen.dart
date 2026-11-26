import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../models/notice.dart';
import '../../widgets/cards/notice_card.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/screen_feedback.dart';
import '../../widgets/headers/admin_header.dart';
import '../../widgets/navigation/admin_bottom_nav.dart';

class PanchayatDashboardScreen extends StatelessWidget {
  const PanchayatDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final time = data.now;
    final active = data.adminNotices
        .where((notice) => notice.statusAt(time) == NoticeStatus.active)
        .toList();
    return Scaffold(
      appBar: const AdminHeader(),
      bottomNavigationBar: const AdminBottomNav(currentTab: AdminTab.dashboard),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Panchayat dashboard', style: AppTypography.headlineLg()),
            const SizedBox(height: 4),
            Text(
              'Manage notices for ${data.community!.villages.length} villages.',
              style: AppTypography.bodyMd(),
            ),
            const SizedBox(height: 16),
            CustomButton(
              label: 'Create notice',
              leadingIcon: Icons.add,
              onPressed: () =>
                  AppRoutes.openTab(context, AppRoutes.createNotice),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide =
                    constraints.maxWidth >=
                    MediaQuery.textScalerOf(context).scale(285);
                final cards = [
                  _Stat(
                    'Active',
                    active.length,
                    Icons.campaign_outlined,
                    AppColors.primary,
                  ),
                  _Stat(
                    'Important',
                    active
                        .where(
                          (notice) =>
                              notice.priority == NoticePriority.important,
                        )
                        .length,
                    Icons.priority_high,
                    AppColors.onWarningContainer,
                  ),
                  _Stat(
                    'Emergency',
                    active
                        .where(
                          (notice) =>
                              notice.priority == NoticePriority.emergency,
                        )
                        .length,
                    Icons.warning_amber,
                    AppColors.onErrorContainer,
                  ),
                ];
                return wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final card in cards) Expanded(child: card),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: cards,
                      );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text('Recent notices', style: AppTypography.titleLg()),
                ),
                TextButton(
                  onPressed: () =>
                      AppRoutes.openTab(context, AppRoutes.manageNotices),
                  child: const Text('Manage notices'),
                ),
              ],
            ),
            if (active.isEmpty)
              const ScreenMessage(
                'There are no active notices for this Panchayat.',
                icon: Icons.campaign_outlined,
              ),
            for (final notice in active.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: NoticeCard(notice: notice, showChannels: true),
              ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final Color color;
  const _Stat(this.label, this.count, this.icon, this.color);

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Icon(icon, color: color),
          Text('$count', style: AppTypography.headlineMd(color: color)),
          Text(
            label,
            style: AppTypography.labelMd(color: color),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
