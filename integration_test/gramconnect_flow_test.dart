import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gramconnect/app/app.dart';
import 'package:gramconnect/core/services/demo_fixtures.dart';
import 'package:gramconnect/core/services/local_demo_storage.dart';
import 'package:gramconnect/core/services/mock_data_service.dart';
import 'package:gramconnect/models/resident_user.dart';
import 'package:gramconnect/widgets/navigation/civic_bottom_nav.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.pumpAndSettle();
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      260,
      scrollable: find.byType(Scrollable).first,
    );
  }
  final visible = target.hitTestable();
  if (visible.evaluate().isEmpty) {
    await tester.ensureVisible(target.first);
    await tester.pumpAndSettle();
  }
  expect(visible, findsWidgets, reason: 'Expected a tappable $target');
  await tester.tap(visible.first);
  await tester.pumpAndSettle();
}

Future<void> _waitFor(WidgetTester tester, Finder target) async {
  for (var i = 0; i < 50 && target.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(target, findsWidgets);
  await tester.pumpAndSettle();
}

Future<void> _label(WidgetTester tester, String text) =>
    _tap(tester, find.text(text));

Future<void> _tab(WidgetTester tester, String text) => _tap(
  tester,
  find.descendant(of: find.byType(CivicBottomNav), matching: find.text(text)),
);

Future<void> _signIn(WidgetTester tester, String phone) async {
  await tester.enterText(find.byKey(const ValueKey('mobile-number')), phone);
  await _label(tester, 'Get demo code');
  final displayed = tester
      .widget<Text>(find.byKey(const ValueKey('demo-code')))
      .data!;
  await tester.enterText(
    find.byKey(const ValueKey('verification-code')),
    displayed.split(': ').last,
  );
  await _label(tester, 'Verify & continue');
}

Future<void> _switch(WidgetTester tester, String action) async {
  await _tab(tester, 'Profile');
  await _label(tester, action);
  await _label(tester, 'Switch accounts');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Android demo verifies roles, publishes an alert and persists resident settings',
    (tester) async {
      final directory = await (await getTemporaryDirectory()).createTemp(
        'gramconnect-integration-',
      );
      final storage = LocalDemoStorage(directory: () async => directory);
      final now = DateTime.now().toUtc();
      final data = MockDataService(storage: storage, clock: () => now);
      final restarted = MockDataService(storage: storage, clock: () => now);
      addTearDown(() async {
        data.dispose();
        restarted.dispose();
        await _deleteTestDirectory(directory);
      });

      await tester.pumpWidget(GramConnectApp(data: data));
      await tester.pumpAndSettle();
      await _label(tester, 'Get started');
      await _label(tester, 'Panchayat administrator sign-in');
      await _signIn(tester, DemoFixtures.residentPhone);
      expect(
        find.text('This demo number has no administrator access.'),
        findsOneWidget,
      );
      await _label(tester, 'Change number');
      await _signIn(tester, DemoFixtures.adminPhone);
      expect(find.text('Panchayat dashboard'), findsOneWidget);

      await _tab(tester, 'Create');
      await tester.enterText(
        find.byKey(const ValueKey('notice-title')),
        'Android integration road notice',
      );
      await tester.enterText(
        find.byKey(const ValueKey('notice-message')),
        'Take the village school entrance.',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await _label(tester, 'Review and publish');
      await _label(tester, 'Publish notice');
      await _waitFor(tester, find.text('Notice published'));

      await _label(tester, 'Back to dashboard');
      await _switch(tester, 'Switch to resident sign-in');
      await _signIn(tester, DemoFixtures.residentPhone);
      await _tab(tester, 'Notifications');
      await _label(tester, 'Android integration road notice');
      await _waitFor(tester, find.text('Notice details'));
      await _tap(tester, find.byTooltip('Copy notice text'));
      await _waitFor(tester, find.text('Notice text copied.'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _tap(tester, find.byTooltip('Notification preferences'));
      await _tap(tester, find.byKey(const ValueKey('normal-app')));
      await _label(tester, 'Save preferences');
      await _waitFor(tester, find.byTooltip('Notification preferences'));
      expect(data.user!.alerts.normalApp, isFalse);

      await tester.pumpWidget(
        GramConnectApp(key: const ValueKey('restart'), data: restarted),
      );
      await tester.pumpAndSettle();
      expect(restarted.user, isNull);
      await _label(tester, 'Get started');
      await _signIn(tester, DemoFixtures.residentPhone);
      expect(restarted.user!.role, UserRole.resident);
      expect(restarted.user!.alerts.normalApp, isFalse);
      final alert = restarted.notifications.singleWhere(
        (entry) => entry.notice.title == 'Android integration road notice',
      );
      expect(alert.unread, isFalse);
    },
  );
}

Future<void> _deleteTestDirectory(Directory directory) async {
  await for (final entry in directory.list()) {
    if (entry is File) {
      try {
        await entry.delete();
      } on PathNotFoundException {
        // An in-flight write can rename its temporary file during teardown.
      }
    }
  }
  await directory.delete();
}
