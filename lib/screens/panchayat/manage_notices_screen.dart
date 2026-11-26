import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/services/mock_auth_service.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/notice.dart';
import '../../widgets/common/screen_feedback.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/headers/admin_header.dart';
import '../../widgets/navigation/admin_bottom_nav.dart';

class ManageNoticesScreen extends StatefulWidget {
  final NoticeStatus initialStatus;
  const ManageNoticesScreen({
    super.key,
    this.initialStatus = NoticeStatus.active,
  });

  @override
  State<ManageNoticesScreen> createState() => _ManageNoticesScreenState();
}

class _ManageNoticesScreenState extends State<ManageNoticesScreen> {
  late NoticeStatus _status = widget.initialStatus;
  String? _removing;

  Future<void> _delete(Notice notice) async {
    final confirmed = await confirmAction(
      context,
      title: 'Delete notice?',
      message:
          '“${notice.title}” will be removed from this demo and its notice board.',
      action: 'Delete notice',
      destructive: true,
    );
    if (!confirmed || !mounted || _removing != null) return;
    final data = AppScope.of(context);
    setState(() => _removing = notice.id);
    try {
      await data.deleteNotice(notice.id);
      if (mounted) showMessage(context, 'Notice deleted.');
    } on DemoException catch (error) {
      if (mounted) showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _removing = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final time = data.now;
    final all = data.adminNotices;
    final notices = all
        .where((notice) => notice.statusAt(time) == _status)
        .toList();
    final community = data.community!;
    return Scaffold(
      appBar: const AdminHeader(),
      bottomNavigationBar: const AdminBottomNav(currentTab: AdminTab.notices),
      body: SafeArea(
        top: false,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: notices.isEmpty ? 2 : notices.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Manage notices',
                          style: AppTypography.headlineLg(),
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.createNotice,
                        ),
                        tooltip: 'Create notice',
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Review notices from ${community.name}.',
                    style: AppTypography.bodyMd(),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final status in [
                        NoticeStatus.active,
                        NoticeStatus.scheduled,
                        NoticeStatus.expired,
                        NoticeStatus.draft,
                      ])
                        ChoiceChip(
                          label: Text(
                            status == NoticeStatus.draft
                                ? 'Drafts'
                                : status.label,
                          ),
                          selected: _status == status,
                          onSelected: (_) => setState(() => _status = status),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
              );
            }
            if (notices.isEmpty) {
              final state = _status == NoticeStatus.draft
                  ? 'draft'
                  : _status.label.toLowerCase();
              return ScreenMessage(
                'There are no $state notices.',
                icon: Icons.article_outlined,
              );
            }
            final notice = notices[index - 1];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        StatusBadge.category(notice.category),
                        StatusBadge.priority(notice.priority),
                        StatusBadge.status(_status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(notice.title, style: AppTypography.titleLg()),
                    Text(
                      community.villageLabel(notice.villageId),
                      style: AppTypography.bodyMd(),
                    ),
                    if (notice.publishedAt != null)
                      Text(
                        DateFormatter.formatDateTime(notice.publishedAt!),
                        style: AppTypography.labelSm(),
                      ),
                    if (_removing == notice.id)
                      const Padding(
                        padding: EdgeInsets.all(8),
                        child: LinearProgressIndicator(
                          semanticsLabel: 'Deleting notice',
                        ),
                      ),
                    Wrap(
                      spacing: 4,
                      children: [
                        TextButton(
                          onPressed: _removing != null
                              ? null
                              : () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.noticeDetails,
                                  arguments: notice.id,
                                ),
                          child: const Text('View notice'),
                        ),
                        if (_status != NoticeStatus.expired)
                          TextButton(
                            onPressed: _removing != null
                                ? null
                                : () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.createNotice,
                                    arguments: notice.id,
                                  ),
                            child: Text(
                              _status == NoticeStatus.draft
                                  ? 'Continue draft'
                                  : 'Edit notice',
                            ),
                          ),
                        TextButton(
                          onPressed: _removing != null
                              ? null
                              : () => _delete(notice),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.error,
                          ),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
