import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

enum ButtonVariant { primary, secondary, outline }

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final ButtonVariant variant;

  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.variant = ButtonVariant.primary,
  });

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (variant) {
      ButtonVariant.primary => (AppColors.primary, AppColors.onPrimary),
      ButtonVariant.secondary => (
        AppColors.secondaryContainer,
        AppColors.onSecondaryContainer,
      ),
      ButtonVariant.outline => (
        AppColors.surfaceContainerLowest,
        AppColors.primary,
      ),
    };
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: AppTypography.labelLg(),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: variant == ButtonVariant.outline
              ? const BorderSide(color: AppColors.outline)
              : BorderSide.none,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: 20),
            const SizedBox(width: 8),
          ],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
          if (trailingIcon != null) ...[
            const SizedBox(width: 8),
            Icon(trailingIcon, size: 20),
          ],
        ],
      ),
    );
  }
}
