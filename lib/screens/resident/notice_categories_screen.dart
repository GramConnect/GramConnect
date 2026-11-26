import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../app/theme/app_typography.dart';
import '../../core/services/demo_fixtures.dart';
import '../../models/notice_category.dart';
import '../../widgets/cards/category_card.dart';
import '../../widgets/cards/notice_card.dart';
import '../../widgets/common/screen_feedback.dart';
import '../../widgets/headers/resident_header.dart';
import '../../widgets/navigation/resident_bottom_nav.dart';

class NoticeCategoriesScreen extends StatelessWidget {
  const NoticeCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notices = AppScope.of(context).residentNotices;
    final counts = <String, int>{};
    for (final notice in notices) {
      counts.update(notice.category, (count) => count + 1, ifAbsent: () => 1);
    }
    CategoryCard card(NoticeCategory category) => CategoryCard(
      category: category,
      count: counts[category.title] ?? 0,
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.noticeList,
        arguments: category.title,
      ),
    );

    return Scaffold(
      appBar: const ResidentHeader(),
      bottomNavigationBar: const ResidentBottomNav(
        currentTab: ResidentTab.categories,
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
            final columns = ((constraints.maxWidth - 20) / (154 * textScale))
                .floor()
                .clamp(1, 3);
            final width =
                (constraints.maxWidth - 32 - (columns - 1) * 12) / columns;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Notice categories', style: AppTypography.headlineLg()),
                const SizedBox(height: 6),
                Text(
                  'Browse active notices for your village by topic.',
                  style: AppTypography.bodyMd(),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final category in DemoFixtures.categories)
                      SizedBox(
                        width: category.isWide
                            ? constraints.maxWidth - 32
                            : width,
                        child: card(category),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class NoticeListScreen extends StatelessWidget {
  final String? category;
  const NoticeListScreen({super.key, this.category});

  @override
  Widget build(BuildContext context) {
    final notices = AppScope.of(context).residentNotices
        .where((notice) => category == null || notice.category == category)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(category ?? 'All notices')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (notices.isEmpty)
              const ScreenMessage(
                'There are no active notices here for your village.',
                icon: Icons.article_outlined,
              ),
            for (final notice in notices)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: NoticeCard(notice: notice),
              ),
          ],
        ),
      ),
    );
  }
}
