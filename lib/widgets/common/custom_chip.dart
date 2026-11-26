import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

class CustomChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final BorderSide? border;
  final VoidCallback? onTap;

  const CustomChip({
    super.key,
    required this.label,
    this.icon,
    this.backgroundColor = AppColors.surfaceContainerLow,
    this.foregroundColor = AppColors.onSurface,
    this.border,
    this.onTap,
  });

  factory CustomChip.verified({String label = 'Official Panchayat Platform'}) {
    return CustomChip(
      label: label,
      icon: Icons.verified,
      backgroundColor: AppColors.successContainer,
      foregroundColor: AppColors.onSuccessContainer,
    );
  }

  factory CustomChip.language({required String label, VoidCallback? onTap}) {
    return CustomChip(
      label: label,
      icon: Icons.translate,
      backgroundColor: AppColors.surfaceContainerLowest,
      foregroundColor: AppColors.onSurface,
      border: const BorderSide(color: AppColors.outlineVariant, width: 1),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(9999),
        border: border != null ? Border.fromBorderSide(border!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: foregroundColor),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: AppTypography.labelMd(color: foregroundColor),
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9999),
        child: chip,
      );
    }

    return chip;
  }
}
