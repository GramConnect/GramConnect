import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

class AdminHeader extends StatelessWidget implements PreferredSizeWidget {
  final Future<bool> Function()? beforeNavigate;
  const AdminHeader({super.key, this.beforeNavigate});

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: preferredSize.height,
      leading: const Padding(
        padding: EdgeInsets.only(left: 12),
        child: Icon(Icons.account_balance, color: AppColors.primary),
      ),
      title: Semantics(
        label: '${data.community!.name}, administrator ${data.user!.name}',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.community!.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.titleMd(),
            ),
            Text(
              'Admin • ${data.user!.name}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSm(),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          tooltip: 'Administrator profile',
          onPressed: () async {
            if (beforeNavigate != null && !await beforeNavigate!()) return;
            if (context.mounted) {
              AppRoutes.openTab(context, AppRoutes.adminProfile);
            }
          },
          icon: const Icon(Icons.account_circle_outlined),
        ),
      ],
    );
  }
}
