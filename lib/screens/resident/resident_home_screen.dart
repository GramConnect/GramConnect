import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/services/demo_fixtures.dart';
import '../../models/notice.dart';
import '../../widgets/cards/notice_card.dart';
import '../../widgets/common/screen_feedback.dart';
import '../../widgets/headers/resident_header.dart';
import '../../widgets/navigation/resident_bottom_nav.dart';

class ResidentHomeScreen extends StatefulWidget {
  const ResidentHomeScreen({super.key});

  @override
  State<ResidentHomeScreen> createState() => _ResidentHomeScreenState();
}

class _ResidentHomeScreenState extends State<ResidentHomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final notices = data.residentNotices;
    final emergency = notices
        .where((notice) => notice.priority == NoticePriority.emergency)
        .firstOrNull;
    final search = _search.text.trim().toLowerCase();
    final matches = notices.where(
      (notice) => '${notice.title} ${notice.description} ${notice.category}'
          .toLowerCase()
          .contains(search),
    );
    final firstName = data.user!.name.split(RegExp(r'\s+')).first;

    return Scaffold(
      appBar: const ResidentHeader(),
      bottomNavigationBar: const ResidentBottomNav(
        currentTab: ResidentTab.home,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Namaste, $firstName ji', style: AppTypography.headlineMd()),
            const SizedBox(height: 4),
            Text(
              'Verified Panchayat notices for your village',
              style: AppTypography.bodyMd(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: 'Search notices',
                hintText: 'Try water, health or schemes',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(_search.clear),
                      ),
              ),
            ),
            const SizedBox(height: 20),
            if (search.isNotEmpty) ...[
              Text('Search results', style: AppTypography.titleLg()),
              const SizedBox(height: 8),
              if (matches.isEmpty)
                const ScreenMessage(
                  'No notices match your search.',
                  icon: Icons.search_off,
                ),
              for (final notice in matches) _notice(notice),
            ] else ...[
              if (emergency != null) ...[
                Text('Important alert', style: AppTypography.titleLg()),
                const SizedBox(height: 8),
                _notice(emergency, emergencyBanner: true),
                const SizedBox(height: 8),
              ],
              _section(
                'Categories',
                () => AppRoutes.openTab(context, AppRoutes.noticeCategories),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in DemoFixtures.categories.take(4))
                    ActionChip(
                      backgroundColor: category.containerColor,
                      label: Text(
                        category.title,
                        style: AppTypography.labelMd(
                          color: AppColors.onSurface,
                        ),
                      ),
                      avatar: Icon(
                        category.icon,
                        size: 18,
                        color: category.iconColor,
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      onPressed: () => Navigator.pushNamed(
                        context,
                        AppRoutes.noticeList,
                        arguments: category.title,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _section(
                'Latest announcements',
                () => Navigator.pushNamed(context, AppRoutes.noticeList),
              ),
              if (notices.isEmpty)
                const ScreenMessage(
                  'There are no active notices for your village.',
                  icon: Icons.campaign_outlined,
                ),
              for (final notice
                  in notices
                      .where((notice) => notice.id != emergency?.id)
                      .take(5))
                _notice(notice),
            ],
          ],
        ),
      ),
    );
  }

  Widget _section(String title, VoidCallback action) => Row(
    children: [
      Expanded(child: Text(title, style: AppTypography.titleLg())),
      TextButton(
        onPressed: action,
        child: Text(title == 'Categories' ? 'All categories' : 'All notices'),
      ),
    ],
  );

  Widget _notice(Notice notice, {bool emergencyBanner = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: NoticeCard(notice: notice, emergencyBanner: emergencyBanner),
  );
}
