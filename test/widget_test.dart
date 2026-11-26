import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gramconnect/app/app.dart';
import 'package:gramconnect/app/routes.dart';
import 'package:gramconnect/app/theme/app_colors.dart';
import 'package:gramconnect/core/services/demo_fixtures.dart';
import 'package:gramconnect/core/services/local_demo_storage.dart';
import 'package:gramconnect/core/services/mock_data_service.dart';
import 'package:gramconnect/models/resident_user.dart';
import 'package:gramconnect/widgets/cards/notice_card.dart';
import 'package:gramconnect/widgets/common/status_badge.dart';
import 'package:gramconnect/widgets/navigation/civic_bottom_nav.dart';

const _mobile = ValueKey('mobile-number');
const _code = ValueKey('verification-code');
const _demoCode = ValueKey('demo-code');

Future<MockDataService> _boot(
  WidgetTester tester, {
  LocalDemoStorage? storage,
}) async {
  final data = MockDataService(
    clock: () => DateTime.utc(2026, 11, 26, 12),
    generateCode: () => '4421',
    storage: storage,
  );
  addTearDown(data.dispose);
  await tester.pumpWidget(GramConnectApp(data: data));
  await tester.pumpAndSettle();
  return data;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.pumpAndSettle();
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      180,
      scrollable: find.byType(Scrollable).first,
    );
  }
  final visible = finder.hitTestable();
  if (visible.evaluate().isEmpty) {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
  }
  expect(visible, findsWidgets, reason: 'Expected a tappable $finder');
  await tester.tap(visible.first, warnIfMissed: true);
  await tester.pumpAndSettle();
}

Future<void> _say(WidgetTester tester, String label) =>
    _tap(tester, find.text(label));

Future<void> _tab(WidgetTester tester, String label) => _tap(
  tester,
  find.descendant(of: find.byType(CivicBottomNav), matching: find.text(label)),
);

Future<void> _codeFor(
  WidgetTester tester,
  String phone, {
  String? value,
}) async {
  await tester.enterText(find.byKey(_mobile), phone);
  await _say(tester, 'Get demo code');
  final code = tester
      .widget<Text>(find.byKey(_demoCode))
      .data!
      .split(': ')
      .last;
  await tester.enterText(find.byKey(_code), value ?? code);
  await _say(tester, 'Verify & continue');
}

Future<void> _enter(WidgetTester tester, {bool admin = false}) async {
  await _say(tester, 'Get started');
  if (admin) await _say(tester, 'Panchayat administrator sign-in');
  await _codeFor(
    tester,
    admin ? DemoFixtures.adminPhone : DemoFixtures.residentPhone,
  );
}

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);

void main() {
  testWidgets(
    'welcome, mobile validation, code verification and Android back',
    (tester) async {
      final data = await _boot(tester);
      expect(find.text('Community notice board'), findsOneWidget);
      await _say(tester, 'Get started');
      expect(find.text('Sign in with your mobile number'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Get started'), findsOneWidget);
      await _say(tester, 'Get started');
      await _say(tester, 'Get demo code');
      expect(
        find.text('Enter a valid 10-digit demo mobile number.'),
        findsOneWidget,
      );
      await _codeFor(tester, DemoFixtures.residentPhone, value: '0000');
      expect(find.text('That code did not match. Try again.'), findsOneWidget);
      expect(data.user, isNull);
      await tester.enterText(find.byKey(_code), '4421');
      await _say(tester, 'Verify & continue');
      expect(find.text('Namaste, Ramesh ji'), findsOneWidget);
      expect(_navigator(tester).canPop(), isFalse);
    },
  );

  testWidgets(
    'unauthenticated and resident route guards block administration',
    (tester) async {
      final data = await _boot(tester);
      _navigator(tester).pushNamed(AppRoutes.panchayatDashboard);
      await tester.pumpAndSettle();
      expect(find.text('Sign in to open this page.'), findsOneWidget);
      await _say(tester, 'Go to sign in');
      await _say(tester, 'Panchayat administrator sign-in');
      expect(find.byKey(_mobile), findsOneWidget);
      expect(find.text('Panchayat dashboard'), findsNothing);
      await _codeFor(tester, DemoFixtures.residentPhone);
      expect(
        find.text('This demo number has no administrator access.'),
        findsOneWidget,
      );
      expect(data.user, isNull);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _codeFor(tester, DemoFixtures.residentPhone);
      _navigator(tester).pushNamed(AppRoutes.createNotice);
      await tester.pumpAndSettle();
      expect(
        find.text('This page is unavailable for your account.'),
        findsOneWidget,
      );
      expect(find.text('Create official notice'), findsNothing);
    },
  );

  testWidgets('new resident registers in a different Panchayat', (
    tester,
  ) async {
    final data = await _boot(tester);
    await _say(tester, 'Get started');
    await _codeFor(tester, '9000000040');
    expect(find.text('Find your community'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Neha Patel');
    await _say(tester, 'Create account');
    expect(
      find.text('Choose your Gram Panchayat and village.'),
      findsOneWidget,
    );
    await _say(tester, 'Gram Panchayat');
    await _tap(tester, find.text('Anandpur Gram Panchayat').last);
    await _tap(tester, find.byType(DropdownButtonFormField<String>).last);
    await _tap(tester, find.text('Nayanagar Village').last);
    await _say(tester, 'Create account');
    expect(data.community!.id, 'anandpur');
    expect(find.text('Namaste, Neha ji'), findsOneWidget);
    expect(
      find.text('Library Registration at Panchayat Bhawan'),
      findsOneWidget,
    );
    expect(find.text('Heavy Rainfall & Low-Lying Area Alert'), findsNothing);
  });

  testWidgets(
    'categories, search, details, missing notice and tab back behavior',
    (tester) async {
      await _boot(tester);
      await _enter(tester);
      await tester.enterText(find.byType(TextField), 'tank');
      await tester.pumpAndSettle();
      expect(find.text('Search results'), findsOneWidget);
      await _say(tester, 'Overhead Tank Cleaning in Ward 3 & 4');
      expect(find.text('Notice details'), findsOneWidget);
      expect(find.byTooltip('Copy notice text'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _tap(tester, find.byTooltip('Clear search'));
      await _tab(tester, 'Categories');
      await _say(tester, 'Water');
      expect(find.text('Overhead Tank Cleaning in Ward 3 & 4'), findsOneWidget);
      expect(
        find.text('Free Eye Checkup Camp at Panchayat Bhawan'),
        findsNothing,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _say(tester, 'Electricity');
      expect(
        find.text('There are no active notices here for your village.'),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _tab(tester, 'Profile');
      await _tab(tester, 'Notifications');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Namaste, Ramesh ji'), findsOneWidget);
      expect(_navigator(tester).canPop(), isFalse);
      _navigator(tester).pushNamed(AppRoutes.noticeDetails, arguments: 123);
      await tester.pumpAndSettle();
      expect(
        find.text('This notice is unavailable or has expired.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'reading an alert and saving preferences updates the resident screens',
    (tester) async {
      final data = await _boot(tester);
      await _enter(tester);
      await _tab(tester, 'Notifications');
      expect(find.text('2 unread'), findsOneWidget);
      await _say(tester, 'Heavy Rainfall & Low-Lying Area Alert');
      expect(find.text('Notice details'), findsOneWidget);
      expect(data.unreadCount, 1);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _tap(tester, find.byTooltip('Notification preferences'));
      await _tap(tester, find.byKey(const ValueKey('normal-app')));
      await _say(tester, 'Save preferences');
      expect(data.user!.alerts.normalApp, isFalse);
      await _tap(tester, find.byTooltip('Notification preferences'));
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const ValueKey('normal-app')))
            .value,
        isFalse,
      );
    },
  );

  testWidgets(
    'edits profile and requires verification after switching accounts',
    (tester) async {
      final data = await _boot(tester);
      await _enter(tester);
      await _tab(tester, 'Profile');
      await _say(tester, 'Edit profile');
      await tester.enterText(find.byType(TextField).last, 'Ravi Verma');
      await _say(tester, 'Save profile');
      expect(data.user!.name, 'Ravi Verma');
      await _say(tester, 'Switch to administrator sign-in');
      await _say(tester, 'Switch accounts');
      expect(find.byKey(_mobile), findsOneWidget);
      expect(data.user, isNull);
      expect(_navigator(tester).canPop(), isFalse);
      await _codeFor(tester, DemoFixtures.adminPhone);
      expect(find.text('Panchayat dashboard'), findsOneWidget);
      await _tab(tester, 'Profile');
      expect(find.text('Administrator profile'), findsOneWidget);
      expect(find.text('Ravi Verma'), findsNothing);
    },
  );

  testWidgets(
    'administrator validates draft, publishes and sees resident change',
    (tester) async {
      final data = await _boot(tester);
      await _enter(tester, admin: true);
      expect(find.text('Panchayat dashboard'), findsOneWidget);
      final emergencyBadge = find.descendant(
        of: find.byType(NoticeCard).first,
        matching: find.byType(StatusBadge),
      );
      expect(
        tester.widget<StatusBadge>(emergencyBadge).backgroundColor,
        AppColors.error,
      );
      await _tab(tester, 'Create');
      await _say(tester, 'Review and publish');
      expect(find.text('Review the title and message above.'), findsOneWidget);
      final title = find.byKey(const ValueKey('notice-title'));
      await tester.scrollUntilVisible(
        title,
        -220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(title, 'Library hours update');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await _say(tester, 'Save draft');
      expect(find.text('Library hours update'), findsOneWidget);
      await _say(tester, 'Continue draft');
      expect(
        tester
            .widget<TextFormField>(find.byKey(const ValueKey('notice-title')))
            .controller!
            .text,
        'Library hours update',
      );
      await tester.enterText(
        find.byKey(const ValueKey('notice-message')),
        'The library opens at 10 AM.',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await _say(tester, 'Review and publish');
      await _say(tester, 'Cancel');
      expect(
        data.adminNotices
            .where((notice) => notice.title == 'Library hours update')
            .single
            .publishedAt,
        isNull,
      );
      await _say(tester, 'Review and publish');
      await _say(tester, 'Publish notice');
      expect(find.text('Notice published'), findsOneWidget);
      expect(find.text('Library hours update'), findsOneWidget);
      await _say(tester, 'Back to dashboard');
      await _tab(tester, 'Profile');
      await _say(tester, 'Switch to resident sign-in');
      await _say(tester, 'Switch accounts');
      await _codeFor(tester, DemoFixtures.residentPhone);
      await _tab(tester, 'Notifications');
      expect(find.text('Library hours update'), findsOneWidget);
    },
  );

  testWidgets('back prompts before discarding notice changes', (tester) async {
    await _boot(tester);
    await _enter(tester, admin: true);
    await _tab(tester, 'Create');
    await tester.enterText(
      find.byKey(const ValueKey('notice-title')),
      'Unfinished',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard unsaved changes?'), findsOneWidget);
    await _say(tester, 'Cancel');
    expect(find.text('Create official notice'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await _say(tester, 'Discard changes');
    expect(find.text('Panchayat dashboard'), findsOneWidget);
  });

  testWidgets('storage startup displays a retryable error', (tester) async {
    await _boot(tester, storage: _RetryStorage());
    expect(
      find.text('Could not open demo data on this device.'),
      findsOneWidget,
    );
    await _say(tester, 'Try again');
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('administrator can cancel and confirm notice deletion', (
    tester,
  ) async {
    final data = await _boot(tester);
    await _enter(tester, admin: true);
    await _tab(tester, 'Notices');
    await _say(tester, 'Expired');
    final target = find.ancestor(
      of: find.text('11 kV Feeder Maintenance Completed'),
      matching: find.byType(Card),
    );
    final delete = find.descendant(of: target, matching: find.text('Delete'));
    await _tap(tester, delete);
    await _say(tester, 'Cancel');
    expect(data.visibleNotice('5'), isNotNull);
    await _tap(tester, delete);
    final confirm = find.descendant(
      of: find.byType(FilledButton),
      matching: find.text('Delete notice'),
    );
    await _tap(tester, confirm);
    expect(data.visibleNotice('5'), isNull);
    expect(find.text('Notice deleted.'), findsOneWidget);
  });

  testWidgets('all screen layouts handle a narrow viewport and 200% text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final data = await _boot(tester);
    expect(tester.takeException(), isNull);
    data.requestCode('9000000049', UserRole.resident);
    data.verifyCode('4421', UserRole.resident);
    for (final route in [
      AppRoutes.login,
      AppRoutes.adminLogin,
      AppRoutes.register,
    ]) {
      _navigator(tester).pushNamed(route);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: route);
      _navigator(tester).pop();
      await tester.pumpAndSettle();
    }
    for (final role in UserRole.values) {
      data.requestCode(
        role == UserRole.resident
            ? DemoFixtures.residentPhone
            : DemoFixtures.adminPhone,
        role,
      );
      data.verifyCode('4421', role);
      final routes = role == UserRole.resident
          ? {
              AppRoutes.residentHome: null,
              AppRoutes.noticeCategories: null,
              AppRoutes.noticeList: 'Government Schemes',
              AppRoutes.noticeDetails: '1',
              AppRoutes.notifications: null,
              AppRoutes.residentProfile: null,
              AppRoutes.notificationPreferences: null,
            }
          : {
              AppRoutes.panchayatDashboard: null,
              AppRoutes.createNotice: null,
              AppRoutes.manageNotices: null,
              AppRoutes.adminProfile: null,
              AppRoutes.noticePublishedConfirmation: '1',
            };
      for (final entry in routes.entries) {
        _navigator(tester).pushNamed(entry.key, arguments: entry.value);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: entry.key);
        final scrollable = find.byType(Scrollable).first;
        if (scrollable.evaluate().isNotEmpty) {
          await tester.drag(scrollable, const Offset(0, -450));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '${entry.key} after scroll',
          );
        }
        _navigator(tester).pop();
        await tester.pumpAndSettle();
      }
      data.signOut();
      await tester.pumpAndSettle();
    }
  });
}

class _RetryStorage extends LocalDemoStorage {
  bool _first = true;

  @override
  Future<Map<String, dynamic>?> read() async {
    if (_first) {
      _first = false;
      throw StateError('Test startup failure');
    }
    return null;
  }

  @override
  Future<void> write(Map<String, Object?> data) async {}
}
