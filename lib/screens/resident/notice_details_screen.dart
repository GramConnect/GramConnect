import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/notice.dart';
import '../../models/resident_user.dart';
import '../../widgets/common/screen_feedback.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/navigation/resident_bottom_nav.dart';

class NoticeDetailsScreen extends StatelessWidget {
  final String? noticeId;
  const NoticeDetailsScreen({super.key, this.noticeId});

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final notice = noticeId == null ? null : data.visibleNotice(noticeId!);
    final community = data.community!;
    if (notice == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Notice details')),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: ScreenMessage('This notice is unavailable or has expired.'),
        ),
      );
    }

    final status = notice.statusAt(data.now);
    final publication = notice.publishedAt;
    final lastValid = notice.expiresAt?.subtract(const Duration(seconds: 1));
    final audience = community.villageLabel(notice.villageId);
    return Scaffold(
      bottomNavigationBar: data.user!.role == UserRole.resident
          ? const ResidentBottomNav()
          : null,
      appBar: AppBar(
        title: const Text('Notice details'),
        actions: [
          if (status == NoticeStatus.active)
            IconButton(
              tooltip: 'Copy notice text',
              icon: const Icon(Icons.content_copy_outlined),
              onPressed: () async {
                final until = lastValid == null
                    ? ''
                    : '\nValid through ${DateFormatter.formatDate(lastValid)}';
                final copyText =
                    'GramConnect demo notice\n${notice.priority.label}: ${notice.title}\n${notice.description}\n${community.name} • $audience$until';
                try {
                  await Clipboard.setData(ClipboardData(text: copyText));
                  if (context.mounted) {
                    showMessage(context, 'Notice text copied.');
                  }
                } on PlatformException {
                  if (context.mounted) {
                    showMessage(context, 'The notice could not be copied.');
                  }
                }
              },
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (notice.priority == NoticePriority.emergency &&
                status == NoticeStatus.active)
              Card(
                color: AppColors.errorContainer,
                child: ListTile(
                  leading: const Icon(
                    Icons.warning_rounded,
                    color: AppColors.error,
                  ),
                  title: Text(
                    'Emergency public alert',
                    style: AppTypography.titleMd(
                      color: AppColors.onErrorContainer,
                    ),
                  ),
                  subtitle: const Text(
                    'Read carefully and share with neighbours who may need this information.',
                  ),
                ),
              ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        StatusBadge.category(notice.category),
                        StatusBadge.priority(notice.priority),
                        if (data.user!.role == UserRole.administrator)
                          StatusBadge.status(status),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(notice.title, style: AppTypography.headlineLg()),
                    const SizedBox(height: 12),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.successContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.verified,
                          color: AppColors.onSuccessContainer,
                        ),
                        title: Text(
                          'Verified by ${community.name}',
                          style: AppTypography.titleMd(
                            color: AppColors.onSuccessContainer,
                          ),
                        ),
                        subtitle: Text(community.location),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SelectableText(
                      notice.description,
                      style: AppTypography.bodyLg(),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    _metadata('Audience', audience),
                    if (publication != null)
                      _metadata(
                        status == NoticeStatus.scheduled
                            ? 'Scheduled for'
                            : 'Published on',
                        DateFormatter.formatDateTime(publication),
                      ),
                    _metadata(
                      'Valid through',
                      lastValid == null
                          ? 'No expiry date'
                          : DateFormatter.formatDate(lastValid),
                    ),
                    _metadata('Alert options', notice.alertChannels),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metadata(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.labelSm()),
        Text(value, style: AppTypography.bodyMd(color: AppColors.onSurface)),
      ],
    ),
  );
}
