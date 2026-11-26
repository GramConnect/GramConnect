import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gramconnect/core/services/demo_fixtures.dart';
import 'package:gramconnect/core/services/local_demo_storage.dart';
import 'package:gramconnect/core/services/mock_auth_service.dart';
import 'package:gramconnect/core/services/mock_data_service.dart';
import 'package:gramconnect/core/utils/date_formatter.dart';
import 'package:gramconnect/models/notice.dart';
import 'package:gramconnect/models/resident_user.dart';

final _epoch = DateTime.utc(2026, 11, 26, 12);
const _code = '1234';

Notice _newNotice({
  String id = '',
  String title = 'Road work update',
  String body = 'Use the east entrance for the next two days.',
  String? village,
  DateTime? expiry,
  NoticePriority priority = NoticePriority.important,
  bool app = true,
  bool sms = false,
}) => Notice(
  id: id,
  title: title,
  description: body,
  category: 'General & Gram Sabha',
  priority: priority,
  panchayatId: 'sundarpur',
  villageId: village,
  expiresAt: expiry,
  appAlert: app,
  smsAlert: sms,
);

MockDataService _service({
  DateTime Function()? clock,
  LocalDemoStorage? storage,
}) => MockDataService(
  clock: clock ?? () => _epoch,
  generateCode: () => _code,
  storage: storage,
);

void _signIn(MockDataService data, UserRole role, String phone) {
  data.signOut();
  data.requestCode(phone, role);
  expect(data.verifyCode(_code, role), isTrue);
}

Future<void> _register(
  MockDataService data,
  String phone,
  String panchayat,
  String village,
) async {
  data.signOut();
  data.requestCode(phone, UserRole.resident);
  expect(data.verifyCode(_code, UserRole.resident), isFalse);
  await data.register('Demo Resident', panchayat, village);
}

void main() {
  test('demo verification normalizes numbers and limits attempts and age', () {
    var now = _epoch;
    final auth = MockAuthService(() => now, generateCode: () => _code);
    expect(
      MockAuthService.normalizePhone('+91 (90000) 00001'),
      DemoFixtures.residentPhone,
    );
    expect(MockAuthService.normalizePhone('+44 90000 00001'), isNull);
    expect(
      () => auth.requestCode('111', UserRole.resident),
      throwsA(isA<DemoException>()),
    );
    auth.requestCode(DemoFixtures.residentPhone, UserRole.resident);
    for (var i = 0; i < 5; i++) {
      expect(
        () => auth.verify('0000', UserRole.resident),
        throwsA(isA<DemoException>()),
      );
    }
    expect(
      () => auth.verify(_code, UserRole.resident),
      throwsA(isA<DemoException>()),
    );
    auth.requestCode(DemoFixtures.residentPhone, UserRole.resident);
    now = now.add(const Duration(minutes: 5));
    expect(
      () => auth.verify(_code, UserRole.resident),
      throwsA(isA<DemoException>()),
    );
  });

  test(
    'resident and unknown numbers cannot authenticate as an administrator',
    () {
      final data = _service();
      addTearDown(data.dispose);
      for (final phone in [DemoFixtures.residentPhone, '9000000010']) {
        data.requestCode(phone, UserRole.administrator);
        expect(
          () => data.verifyCode(_code, UserRole.administrator),
          throwsA(isA<DemoException>()),
        );
      }
      data.requestCode(DemoFixtures.adminPhone, UserRole.resident);
      expect(
        () => data.verifyCode(_code, UserRole.resident),
        throwsA(isA<DemoException>()),
      );
      expect(data.user, isNull);
      expect(data.adminNotices, isEmpty);
      expect(data.visibleNotice('1'), isNull);
      _signIn(data, UserRole.administrator, DemoFixtures.adminPhone);
      expect(data.user!.role, UserRole.administrator);
      data.signOut();
      expect(
        () => data.verifyCode(_code, UserRole.administrator),
        throwsA(isA<DemoException>()),
      );
    },
  );

  test('registration requires a verified number and a village in the selected Panchayat', () async {
    final data = _service();
    addTearDown(data.dispose);
    await expectLater(
      data.register('Demo', 'sundarpur', 'rampur'),
      throwsA(isA<DemoException>()),
    );
    data.requestCode('9000000010', UserRole.resident);
    expect(data.verifyCode(_code, UserRole.resident), isFalse);
    await expectLater(
      data.register('Demo', 'anandpur', 'rampur'),
      throwsA(isA<DemoException>()),
    );
    await data.register('  Neha   Patel  ', 'anandpur', 'nayanagar');
    expect(data.user!.name, 'Neha   Patel');
    expect(data.community!.id, 'anandpur');
    expect(data.residentNotices.map((notice) => notice.id), ['8']);
  });

  test(
    'only an administrator of the owning Panchayat can write notices',
    () async {
      final data = _service();
      addTearDown(data.dispose);
      await expectLater(
        data.saveNotice(_newNotice(), publication: _epoch),
        throwsA(isA<DemoException>()),
      );
      _signIn(data, UserRole.resident, DemoFixtures.residentPhone);
      await expectLater(data.deleteNotice('1'), throwsA(isA<DemoException>()));
      await expectLater(
        data.saveNotice(_newNotice(), publication: _epoch),
        throwsA(isA<DemoException>()),
      );
      expect(data.visibleNotice('7'), isNull);
      expect(data.visibleNotice('missing'), isNull);
      _signIn(data, UserRole.administrator, DemoFixtures.secondAdminPhone);
      expect(data.adminNotices.map((notice) => notice.id), ['8']);
      expect(data.visibleNotice('1'), isNull);
      await expectLater(data.deleteNotice('1'), throwsA(isA<DemoException>()));
      await expectLater(
        data.saveNotice(_newNotice(id: '1'), publication: _epoch),
        throwsA(isA<DemoException>()),
      );
      await expectLater(
        data.saveNotice(_newNotice(village: 'rampur'), publication: _epoch),
        throwsA(isA<DemoException>()),
      );
    },
  );

  test(
    'village targeting applies to the feed, alerts, and direct notice reads',
    () async {
      final data = _service();
      addTearDown(data.dispose);
      await _register(data, '9000000011', 'sundarpur', 'kishanpur');
      _signIn(data, UserRole.administrator, DemoFixtures.adminPhone);
      final notice = await data.saveNotice(
        _newNotice(village: 'kishanpur'),
        publication: _epoch,
      );
      _signIn(data, UserRole.resident, DemoFixtures.residentPhone);
      expect(data.visibleNotice(notice.id), isNull);
      expect(
        data.notifications.map((entry) => entry.notice.id),
        isNot(contains(notice.id)),
      );
      _signIn(data, UserRole.resident, '9000000011');
      expect(data.visibleNotice(notice.id), notice);
      expect(data.residentNotices, contains(notice));
      expect(data.notifications.single.notice, notice);
      await data.markRead(notice.id);
      expect(data.unreadCount, 0);
    },
  );

  test(
    'administrator can save a partial draft, publish it once, edit, and delete',
    () async {
      final data = _service();
      addTearDown(data.dispose);
      _signIn(data, UserRole.administrator, DemoFixtures.adminPhone);
      await expectLater(
        data.saveNotice(_newNotice(title: ' '), publication: _epoch),
        throwsA(isA<DemoException>()),
      );
      final draft = await data.saveNotice(
        _newNotice(body: ''),
        publication: null,
      );
      expect(draft.statusAt(data.now), NoticeStatus.draft);
      await expectLater(
        data.saveNotice(
          _newNotice(id: draft.id, body: ''),
          publication: _epoch,
        ),
        throwsA(isA<DemoException>()),
      );
      final live = await data.saveNotice(
        _newNotice(id: draft.id, village: 'rampur'),
        publication: _epoch,
      );
      expect(live.id, draft.id);
      final updated = await data.saveNotice(
        _newNotice(
          id: live.id,
          body: 'Use a new entrance.',
          village: 'devgaon',
          sms: true,
          priority: NoticePriority.emergency,
        ),
        publication: _epoch,
      );
      expect(updated.id, live.id);
      expect(updated.villageId, 'rampur');
      expect(updated.smsAlert, isFalse);
      expect(updated.priority, NoticePriority.important);
      expect(updated.description, 'Use a new entrance.');
      _signIn(data, UserRole.resident, DemoFixtures.residentPhone);
      expect(
        data.notifications.where((entry) => entry.notice.id == live.id),
        hasLength(1),
      );
      _signIn(data, UserRole.administrator, DemoFixtures.adminPhone);
      await data.deleteNotice(live.id);
      _signIn(data, UserRole.resident, DemoFixtures.residentPhone);
      expect(
        data.notifications.where((entry) => entry.notice.id == live.id),
        isEmpty,
      );
      expect(data.visibleNotice(live.id), isNull);
    },
  );

  test('future notices activate at the appointed time and expire at the exclusive end', () async {
    var now = _epoch;
    final data = _service(clock: () => now);
    addTearDown(data.dispose);
    _signIn(data, UserRole.administrator, DemoFixtures.adminPhone);
    final day = DateTime(2026, 11, 27);
    final start = DateFormatter.startOfIndiaDay(day);
    final end = DateFormatter.expiryAfter(day);
    expect(start, DateTime.utc(2026, 11, 26, 18, 30));
    expect(end, DateTime.utc(2026, 11, 27, 18, 30));
    await expectLater(
      data.saveNotice(_newNotice(expiry: start), publication: start),
      throwsA(isA<DemoException>()),
    );
    final notice = await data.saveNotice(
      _newNotice(expiry: end),
      publication: start,
    );
    expect(notice.statusAt(now), NoticeStatus.scheduled);
    _signIn(data, UserRole.resident, DemoFixtures.residentPhone);
    expect(data.visibleNotice(notice.id), isNull);
    await data.updatePreferences(const AlertPreferences(importantApp: false));
    now = start;
    data.refresh();
    expect(data.visibleNotice(notice.id), notice);
    expect(
      data.notifications.map((entry) => entry.notice.id),
      isNot(contains(notice.id)),
    );
    now = end;
    data.refresh();
    expect(data.visibleNotice(notice.id), isNull);
    expect(notice.statusAt(now), NoticeStatus.expired);
  });

  test('board-only notices stay visible and emergency in-app alerts are always enabled', () async {
    final data = _service();
    addTearDown(data.dispose);
    _signIn(data, UserRole.resident, DemoFixtures.residentPhone);
    await data.updatePreferences(
      const AlertPreferences(
        normalApp: false,
        importantApp: false,
        importantSms: false,
      ),
    );
    _signIn(data, UserRole.administrator, DemoFixtures.adminPhone);
    final quiet = await data.saveNotice(
      _newNotice(app: false),
      publication: _epoch,
    );
    final urgent = await data.saveNotice(
      _newNotice(app: false, priority: NoticePriority.emergency),
      publication: _epoch,
    );
    expect((urgent.appAlert, urgent.smsAlert), (true, true));
    _signIn(data, UserRole.resident, DemoFixtures.residentPhone);
    expect(data.visibleNotice(quiet.id), quiet);
    expect(
      data.notifications.map((entry) => entry.notice.id),
      isNot(contains(quiet.id)),
    );
    expect(
      data.notifications.map((entry) => entry.notice.id),
      contains(urgent.id),
    );
  });

  test(
    'local data persists across app launches while sessions stay in memory',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'gramconnect-test-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final storage = LocalDemoStorage(directory: () async => directory);
      final first = _service(storage: storage);
      addTearDown(first.dispose);
      await first.load();
      _signIn(first, UserRole.resident, DemoFixtures.residentPhone);
      await first.updateProfile('Stored Resident', 'Marathi');
      await first.updatePreferences(const AlertPreferences(normalApp: false));
      await first.markRead('1');
      _signIn(first, UserRole.administrator, DemoFixtures.adminPhone);
      final draft = await first.saveNotice(
        _newNotice(body: ''),
        publication: null,
      );
      final second = _service(storage: storage);
      addTearDown(second.dispose);
      await second.load();
      expect(second.user, isNull);
      _signIn(second, UserRole.resident, DemoFixtures.residentPhone);
      expect(second.user!.name, 'Stored Resident');
      expect(second.user!.preferredLanguage, 'Marathi');
      expect(second.user!.alerts.normalApp, isFalse);
      expect(second.unreadCount, 1);
      _signIn(second, UserRole.administrator, DemoFixtures.adminPhone);
      expect(second.visibleNotice(draft.id)!.title, draft.title);
    },
  );

  test('failed writes roll back and a retry can succeed', () async {
    final storage = _FailingStorage();
    final data = _service(storage: storage);
    addTearDown(data.dispose);
    await data.load();
    _signIn(data, UserRole.resident, DemoFixtures.residentPhone);
    storage.fail = true;
    await expectLater(
      data.updateProfile('New name', 'Hindi'),
      throwsA(isA<DemoException>()),
    );
    expect(data.user!.name, DemoFixtures.resident.name);
    storage.fail = false;
    await data.updateProfile('New name', 'Hindi');
    expect(data.user!.name, 'New name');
  });
}

class _FailingStorage extends LocalDemoStorage {
  bool fail = false;

  @override
  Future<Map<String, dynamic>?> read() async => null;

  @override
  Future<void> write(Map<String, Object?> data) async {
    if (fail) throw const FileSystemException('Test failure');
  }
}
