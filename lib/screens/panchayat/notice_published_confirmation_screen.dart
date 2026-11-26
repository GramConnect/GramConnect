import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/notice.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/screen_feedback.dart';

class NoticePublishedConfirmationScreen extends StatelessWidget {
  final String? noticeId;
  const NoticePublishedConfirmationScreen({super.key, this.noticeId});

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final notice = noticeId == null ? null : data.visibleNotice(noticeId!);
    final status = notice?.statusAt(data.now);
    final scheduled = status == NoticeStatus.scheduled;
    final available = scheduled || status == NoticeStatus.active;
    final title = !available
        ? 'Publication unavailable'
        : scheduled
        ? 'Notice scheduled'
        : 'Notice published';
    return Scaffold(
      appBar: AppBar(title: const Text('GramConnect')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 20),
            Center(
              child: CircleAvatar(
                backgroundColor: AppColors.successContainer,
                radius: 42,
                child: Icon(
                  !available
                      ? Icons.info_outline
                      : scheduled
                      ? Icons.schedule
                      : Icons.check_circle_outline,
                  size: 46,
                  color: AppColors.onSuccessContainer,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.headlineLg(),
            ),
            const SizedBox(height: 8),
            if (!available)
              const ScreenMessage(
                'There is no current or scheduled publication to show.',
              )
            else ...[
              Text(
                scheduled
                    ? 'The notice will appear on this device at the time shown below.'
                    : 'The notice is visible to matching demo accounts on this device.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd(),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(
                          notice!.title,
                          style: AppTypography.titleLg(),
                        ),
                        subtitle: Text(notice.priority.label),
                      ),
                      ListTile(
                        leading: const Icon(Icons.location_on_outlined),
                        title: const Text('Audience'),
                        subtitle: Text(
                          data.community!.villageLabel(notice.villageId),
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.schedule),
                        title: Text(
                          scheduled ? 'Scheduled for' : 'Published on',
                        ),
                        subtitle: Text(
                          DateFormatter.formatDateTime(notice.publishedAt!),
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.notifications_outlined),
                        title: const Text('Alert options'),
                        subtitle: Text(
                          '${notice.alertChannels}${notice.smsAlert ? '\nNo SMS was sent.' : ''}',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CustomButton(
                label: 'View notice',
                leadingIcon: Icons.article_outlined,
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.noticeDetails,
                  arguments: notice.id,
                ),
              ),
              const SizedBox(height: 8),
            ],
            CustomButton(
              label: 'Manage notices',
              variant: ButtonVariant.outline,
              onPressed: () => AppRoutes.openTab(
                context,
                AppRoutes.manageNotices,
                arguments: scheduled
                    ? NoticeStatus.scheduled
                    : NoticeStatus.active,
              ),
            ),
            TextButton(
              onPressed: () =>
                  AppRoutes.openTab(context, AppRoutes.panchayatDashboard),
              child: const Text('Back to dashboard'),
            ),
          ],
        ),
      ),
    );
  }
}
