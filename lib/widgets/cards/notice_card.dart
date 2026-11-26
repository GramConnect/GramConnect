import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/notice.dart';
import '../common/status_badge.dart';

class NoticeCard extends StatelessWidget {
  final Notice notice;
  final bool showChannels;
  final bool emergencyBanner;

  const NoticeCard({
    super.key,
    required this.notice,
    this.showChannels = false,
    this.emergencyBanner = false,
  });

  @override
  Widget build(BuildContext context) {
    final community = AppScope.of(context).community!;
    final publication = notice.publishedAt;
    final color = emergencyBanner
        ? AppColors.onErrorContainer
        : AppColors.onSurface;
    return Card(
      margin: EdgeInsets.zero,
      color: emergencyBanner ? AppColors.errorContainer : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.noticeDetails,
          arguments: notice.id,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (emergencyBanner ||
                      (notice.priority == NoticePriority.emergency &&
                          notice.category == notice.priority.label))
                    StatusBadge.priority(NoticePriority.emergency)
                  else ...[
                    StatusBadge.category(notice.category),
                    if (notice.priority != NoticePriority.normal &&
                        notice.category != notice.priority.label)
                      StatusBadge.priority(notice.priority),
                  ],
                  if (publication != null)
                    Text(
                      DateFormatter.formatDate(publication),
                      style: AppTypography.labelSm(color: color),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(notice.title, style: AppTypography.titleLg(color: color)),
              const SizedBox(height: 4),
              Text(
                notice.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMd(color: color),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    showChannels
                        ? Icons.notifications_outlined
                        : Icons.verified,
                    size: 16,
                    color: emergencyBanner
                        ? color
                        : AppColors.onSuccessContainer,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      showChannels
                          ? notice.alertChannels
                          : 'Verified • ${community.name}',
                      style: AppTypography.labelSm(
                        color: emergencyBanner
                            ? color
                            : AppColors.onSuccessContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right, size: 18, color: color),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
