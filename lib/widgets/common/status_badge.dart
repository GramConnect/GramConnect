import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../models/notice.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color backgroundColor;
  final Color foregroundColor;

  const StatusBadge({
    super.key,
    required this.label,
    this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  factory StatusBadge.priority(NoticePriority priority) {
    switch (priority) {
      case NoticePriority.emergency:
        return const StatusBadge(
          label: 'Emergency',
          icon: Icons.warning_rounded,
          backgroundColor: AppColors.error,
          foregroundColor: AppColors.onError,
        );
      case NoticePriority.important:
        return const StatusBadge(
          label: 'Important',
          icon: Icons.priority_high,
          backgroundColor: AppColors.warningContainer,
          foregroundColor: AppColors.onWarningContainer,
        );
      case NoticePriority.normal:
        return const StatusBadge(
          label: 'Normal',
          backgroundColor: AppColors.surfaceContainer,
          foregroundColor: AppColors.onSurfaceVariant,
        );
    }
  }

  factory StatusBadge.status(NoticeStatus status) {
    switch (status) {
      case NoticeStatus.active:
        return const StatusBadge(
          label: 'Active',
          backgroundColor: AppColors.successContainer,
          foregroundColor: AppColors.onSuccessContainer,
        );
      case NoticeStatus.expired:
        return const StatusBadge(
          label: 'Expired',
          backgroundColor: AppColors.surfaceContainerHigh,
          foregroundColor: AppColors.onSurfaceVariant,
        );
      case NoticeStatus.draft:
        return const StatusBadge(
          label: 'Draft',
          backgroundColor: AppColors.warningContainer,
          foregroundColor: AppColors.onWarningContainer,
        );
      case NoticeStatus.scheduled:
        return const StatusBadge(
          label: 'Scheduled',
          backgroundColor: AppColors.infoContainer,
          foregroundColor: AppColors.onInfoContainer,
        );
    }
  }

  factory StatusBadge.category(String category) {
    return StatusBadge(
      label: category,
      backgroundColor: AppColors.secondaryContainer,
      foregroundColor: AppColors.onSecondaryContainer,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: AppTypography.labelSm(color: foregroundColor)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
