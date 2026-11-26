import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

class ResidentHeader extends StatelessWidget implements PreferredSizeWidget {
  final bool showPreferences;
  const ResidentHeader({super.key, this.showPreferences = false});

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final community = data.community!;
    final village = community.villageLabel(data.user!.villageId);
    final unread = data.unreadCount;
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: preferredSize.height,
      titleSpacing: 16,
      title: Semantics(
        label: '$village, ${community.name}',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              village,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.titleMd(),
            ),
            Text(
              community.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSm(),
            ),
          ],
        ),
      ),
      leadingWidth: 52,
      leading: const Padding(
        padding: EdgeInsets.only(left: 14),
        child: Icon(Icons.location_on_outlined, color: AppColors.primary),
      ),
      actions: [
        if (showPreferences)
          IconButton(
            tooltip: 'Notification preferences',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.notificationPreferences),
          )
        else
          IconButton(
            tooltip: unread == 0
                ? 'Notifications'
                : 'Notifications, $unread unread',
            onPressed: () =>
                AppRoutes.openTab(context, AppRoutes.notifications),
            icon: Badge(
              label: Text('$unread'),
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        IconButton(
          tooltip: 'Resident profile',
          onPressed: () =>
              AppRoutes.openTab(context, AppRoutes.residentProfile),
          icon: const Icon(Icons.account_circle_outlined),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
