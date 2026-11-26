import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/services/demo_fixtures.dart';
import '../../core/services/mock_auth_service.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/notice.dart';
import '../../widgets/common/screen_feedback.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/headers/resident_header.dart';
import '../../widgets/navigation/resident_bottom_nav.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    return Scaffold(
      appBar: const ResidentHeader(showPreferences: true),
      bottomNavigationBar: const ResidentBottomNav(
        currentTab: ResidentTab.notifications,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Notifications', style: AppTypography.headlineLg()),
            const SizedBox(height: 6),
            Text(
              data.unreadCount == 0
                  ? 'You’re caught up.'
                  : '${data.unreadCount} unread',
              style: AppTypography.bodyMd(),
            ),
            const SizedBox(height: 14),
            if (data.notifications.isEmpty)
              const ScreenMessage(
                'No active notice alerts for your village.',
                icon: Icons.notifications_none,
              ),
            for (final entry in data.notifications)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                color: entry.notice.priority == NoticePriority.emergency
                    ? AppColors.errorContainer
                    : null,
                child: InkWell(
                  onTap: () async {
                    if (entry.unread) {
                      try {
                        await data.markRead(entry.notice.id);
                      } on DemoException catch (error) {
                        if (context.mounted) {
                          showMessage(context, error.message);
                        }
                        return;
                      }
                    }
                    if (context.mounted &&
                        ModalRoute.of(context)?.isCurrent == true) {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.noticeDetails,
                        arguments: entry.notice.id,
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          DemoFixtures.categories
                              .firstWhere(
                                (category) =>
                                    category.title == entry.notice.category,
                              )
                              .icon,
                          color:
                              entry.notice.priority == NoticePriority.emergency
                              ? AppColors.error
                              : AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  StatusBadge.priority(entry.notice.priority),
                                  if (entry.unread)
                                    const StatusBadge(
                                      label: 'Unread',
                                      backgroundColor: AppColors.infoContainer,
                                      foregroundColor:
                                          AppColors.onInfoContainer,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                entry.notice.title,
                                style: AppTypography.titleMd(),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                entry.notice.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodyMd(),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                DateFormatter.formatDateTime(
                                  entry.notice.publishedAt!,
                                ),
                                style: AppTypography.labelSm(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
