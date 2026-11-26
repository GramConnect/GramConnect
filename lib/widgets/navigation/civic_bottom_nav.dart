import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

typedef CivicDestination = ({
  String label,
  IconData icon,
  IconData selectedIcon,
  String route,
});

class CivicBottomNav extends StatelessWidget {
  final List<CivicDestination> destinations;
  final int selected;
  final Future<bool> Function()? beforeNavigate;

  const CivicBottomNav({
    super.key,
    required this.destinations,
    required this.selected,
    this.beforeNavigate,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surfaceContainerLowest,
    shape: const Border(top: BorderSide(color: AppColors.outlineVariant)),
    child: SafeArea(
      top: false,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, destination) in destinations.indexed)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: index == selected,
                  label: destination.label,
                  excludeSemantics: true,
                  onTap: () => _open(context, index, destination.route),
                  child: InkWell(
                    onTap: () => _open(context, index, destination.route),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 80),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 8,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: index == selected
                                    ? AppColors.secondaryContainer
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                index == selected
                                    ? destination.selectedIcon
                                    : destination.icon,
                                color: index == selected
                                    ? AppColors.primary
                                    : AppColors.onSurfaceVariant,
                                size: 22,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              destination.label,
                              textAlign: TextAlign.center,
                              style: AppTypography.labelSm(
                                color: index == selected
                                    ? AppColors.primary
                                    : AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Future<void> _open(BuildContext context, int index, String route) async {
    if (index == selected) return;
    if (beforeNavigate != null && !await beforeNavigate!()) return;
    if (context.mounted) AppRoutes.openTab(context, route);
  }
}
