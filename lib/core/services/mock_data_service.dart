import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show StringCharacters;

import '../../models/notice.dart';
import '../../models/resident_user.dart';
import 'demo_fixtures.dart';
import 'local_demo_storage.dart';
import 'mock_auth_service.dart';

class MockDataService extends ChangeNotifier {
  final LocalDemoStorage? _storage;
  final DateTime Function() _clock;
  final bool _watchClock;
  final MockAuthService _auth;
  late _DemoData _data;
  Future<void> _pending = Future.value();
  Timer? _timer;
  bool _disposed = false;
  String? _sessionPhone;
  int _sessionVersion = 0;

  MockDataService({
    this._storage,
    DateTime Function()? clock,
    String Function()? generateCode,
  }) : _clock = clock ?? DateTime.now,
       _watchClock = clock == null,
       _auth = MockAuthService(
         clock ?? DateTime.now,
         generateCode: generateCode,
       ) {
    _data = _DemoData.seeded(now);
  }

  DateTime get now => _clock().toUtc();

  Future<void> load() async {
    final saved = await _storage?.read();
    if (saved != null) {
      _data = _DemoData.fromJson(saved);
    } else {
      await _storage?.write(_data.toJson());
    }
    refresh();
  }

  ResidentUser? get user =>
      DemoFixtures.admins[_sessionPhone] ?? _data.residents[_sessionPhone];
  Panchayat? get community => DemoFixtures.panchayats[user?.panchayatId];

  String requestCode(String phone, UserRole role) {
    if (user != null) {
      throw const DemoException('Sign out before switching accounts.');
    }
    return _auth.requestCode(phone, role);
  }

  bool verifyCode(String code, UserRole role) {
    if (user != null) {
      throw const DemoException('Sign out before switching accounts.');
    }
    final phone = _auth.verify(code, role);
    if (role == UserRole.administrator) {
      if (!DemoFixtures.admins.containsKey(phone)) {
        _auth.clear();
        throw const DemoException(
          'This demo number has no administrator access.',
        );
      }
    } else if (DemoFixtures.admins.containsKey(phone)) {
      _auth.clear();
      throw const DemoException(
        'Use administrator sign-in for this demo number.',
      );
    } else if (!_data.residents.containsKey(phone)) {
      return false;
    }
    _auth.clear();
    _sessionPhone = phone;
    _sessionVersion++;
    notifyListeners();
    return true;
  }

  void cancelVerification() => _auth.clear();

  bool get canRegister => user == null && _auth.hasVerifiedResident;

  void signOut() {
    _auth.clear();
    _sessionPhone = null;
    _sessionVersion++;
    notifyListeners();
  }

  Future<void> register(
    String name,
    String panchayatId,
    String villageId,
  ) async {
    final version = _sessionVersion;
    final phone = await _commit((data) {
      final phone = _auth.verifiedResidentPhone();
      if (user != null ||
          data.residents.containsKey(phone) ||
          DemoFixtures.admins.containsKey(phone)) {
        throw const DemoException(
          'This number already has an account. Sign in to continue.',
        );
      }
      if (DemoFixtures.panchayats[panchayatId]?.villages.containsKey(
            villageId,
          ) !=
          true) {
        throw const DemoException('Select a village in your Gram Panchayat.');
      }
      final account = ResidentUser(
        name: _validateName(name),
        phone: phone,
        panchayatId: panchayatId,
        villageId: villageId,
      );
      data.residents[phone] = account;
      _updatePendingAlerts(data, account);
      return phone;
    });
    if (version != _sessionVersion) return;
    _auth.clear();
    _sessionPhone = phone;
    _sessionVersion++;
    notifyListeners();
  }

  Future<void> updateProfile(String name, String language) => _commit((data) {
    final resident = _requireRole(UserRole.resident);
    if (!DemoFixtures.languages.contains(language)) {
      throw const DemoException('Choose a language.');
    }
    data.residents[resident.phone] = resident.copyWith(
      name: _validateName(name),
      language: language,
    );
  });

  Future<void> updatePreferences(AlertPreferences preferences) =>
      _commit((data) {
        final resident = _requireRole(UserRole.resident)
            .copyWith(alerts: preferences);
        data.residents[resident.phone] = resident;
        _updatePendingAlerts(data, resident);
      });

  static String _validateName(String value) {
    final name = value.trim();
    if (name.isEmpty || name.characters.length > 60) {
      throw const DemoException('Enter a name between 1 and 60 characters.');
    }
    return name;
  }

  List<Notice> get residentNotices {
    final resident = user;
    if (resident == null || resident.role != UserRole.resident) return const [];
    final time = now;
    return _sorted(
      _data.notices.values.where(
        (notice) =>
            _matches(notice, resident) &&
            notice.statusAt(time) == NoticeStatus.active,
      ),
    );
  }

  List<Notice> get adminNotices {
    final admin = user;
    if (admin == null || admin.role != UserRole.administrator) return const [];
    return _sorted(
      _data.notices.values.where(
        (notice) => notice.panchayatId == admin.panchayatId,
      ),
    );
  }

  Notice? visibleNotice(String id) {
    final notice = _data.notices[id];
    final account = user;
    if (notice == null ||
        account == null ||
        notice.panchayatId != account.panchayatId) {
      return null;
    }
    if (account.role == UserRole.administrator) return notice;
    if (_matches(notice, account) &&
        notice.statusAt(now) == NoticeStatus.active) {
      return notice;
    }
    return null;
  }

  static List<Notice> _sorted(Iterable<Notice> notices) {
    final result = notices.toList();
    result.sort((a, b) {
      final first = a.publishedAt;
      final second = b.publishedAt;
      if (first == null) return second == null ? b.id.compareTo(a.id) : 1;
      return second == null ? -1 : second.compareTo(first);
    });
    return result;
  }

  static bool _matches(Notice notice, ResidentUser resident) =>
      notice.panchayatId == resident.panchayatId &&
      (notice.villageId == null || notice.villageId == resident.villageId);

  static bool _acceptsAlert(Notice notice, ResidentUser resident) =>
      notice.appAlert &&
      _matches(notice, resident) &&
      switch (notice.priority) {
        NoticePriority.normal => resident.alerts.normalApp,
        NoticePriority.important => resident.alerts.importantApp,
        NoticePriority.emergency => true,
      };

  static bool _acceptsSms(Notice notice, ResidentUser resident) =>
      notice.smsAlert &&
      _matches(notice, resident) &&
      switch (notice.priority) {
        NoticePriority.normal => resident.alerts.normalSms,
        NoticePriority.important => resident.alerts.importantSms,
        NoticePriority.emergency => true,
      };

  void _updatePendingAlerts(_DemoData data, ResidentUser resident) {
    final alerts = data.alerts.putIfAbsent(resident.phone, () => {});
    for (final notice in data.notices.values.where(
      (notice) => notice.statusAt(now) == NoticeStatus.scheduled,
    )) {
      if (_acceptsAlert(notice, resident)) {
        alerts[notice.id] = false;
      } else {
        alerts.remove(notice.id);
      }
    }
  }

  ({int inApp, int sms}) previewRecipients(Notice notice) {
    final admin = _requireRole(UserRole.administrator);
    if (notice.panchayatId != admin.panchayatId) {
      throw const DemoException('This notice is unavailable.');
    }
    final residents = _data.residents.values;
    return (
      inApp: residents
          .where((resident) => _acceptsAlert(notice, resident))
          .length,
      sms: residents.where((resident) => _acceptsSms(notice, resident)).length,
    );
  }

  Future<Notice> saveNotice(
    Notice input, {
    required DateTime? publication,
    NoticeStatus? expectedStatus,
  }) => _commit((data) {
    final admin = _requireRole(UserRole.administrator);
    final panchayat = DemoFixtures.panchayats[admin.panchayatId]!;
    final existing = input.id.isEmpty ? null : data.notices[input.id];
    final time = now;
    if (input.id.isNotEmpty &&
        (existing == null ||
            existing.panchayatId != admin.panchayatId ||
            existing.statusAt(time) == NoticeStatus.expired)) {
      throw const DemoException('This notice can no longer be edited.');
    }
    final isLive = existing?.statusAt(time) == NoticeStatus.active;
    if (expectedStatus != null && existing?.statusAt(time) != expectedStatus) {
      throw const DemoException(
        'The notice status changed. Review the current fields and try again.',
      );
    }
    final title = input.title.trim();
    final description = input.description.trim();
    final needsMessage = isLive || publication != null;
    if (title.isEmpty ||
        title.characters.length > 100 ||
        (needsMessage && description.isEmpty) ||
        description.characters.length > 2000) {
      throw const DemoException(
        'Use a title of up to 100 characters and a message of up to 2,000 characters.',
      );
    }
    if (!DemoFixtures.categories.any(
          (category) => category.title == input.category,
        ) ||
        (input.villageId != null &&
            !panchayat.villages.containsKey(input.villageId))) {
      throw const DemoException('Choose a valid category and audience.');
    }
    final start = isLive ? existing!.publishedAt : publication;
    if (input.expiresAt case final end?
        when !end.isAfter(time) || (start != null && !end.isAfter(start))) {
      throw const DemoException(
        'Choose a valid-until date on or after publication and today.',
      );
    }
    var id = input.id;
    if (id.isEmpty) {
      var sequence = time.microsecondsSinceEpoch;
      do {
        id = 'notice-${sequence++}';
      } while (data.notices.containsKey(id));
    }
    final priority = isLive ? existing!.priority : input.priority;
    final notice = Notice(
      id: id,
      title: title,
      description: description,
      category: input.category,
      priority: priority,
      panchayatId: panchayat.id,
      villageId: isLive ? existing!.villageId : input.villageId,
      publishedAt: start,
      expiresAt: input.expiresAt,
      plannedPublication: start == null ? input.plannedPublication : null,
      appAlert:
          priority == NoticePriority.emergency ||
          (isLive ? existing!.appAlert : input.appAlert),
      smsAlert:
          priority == NoticePriority.emergency ||
          (isLive ? existing!.smsAlert : input.smsAlert),
    );
    data.notices[id] = notice;
    if (!isLive) {
      for (final resident in data.residents.values) {
        final alerts = data.alerts.putIfAbsent(resident.phone, () => {});
        if (start != null && _acceptsAlert(notice, resident)) {
          alerts[id] = false;
        } else {
          alerts.remove(id);
        }
      }
    }
    return notice;
  });

  Future<void> deleteNotice(String id) => _commit((data) {
    final admin = _requireRole(UserRole.administrator);
    if (data.notices[id]?.panchayatId != admin.panchayatId) {
      throw const DemoException('This notice is unavailable.');
    }
    data.notices.remove(id);
    for (final alerts in data.alerts.values) {
      alerts.remove(id);
    }
  });

  List<({Notice notice, bool unread})> get notifications {
    final alerts = _data.alerts[_sessionPhone] ?? const <String, bool>{};
    return [
      for (final notice in residentNotices)
        if (alerts.containsKey(notice.id))
          (notice: notice, unread: !alerts[notice.id]!),
    ];
  }

  int get unreadCount => notifications.where((entry) => entry.unread).length;

  Future<void> markRead(String id) => _commit((data) {
    final resident = _requireRole(UserRole.resident);
    final alerts = data.alerts[resident.phone];
    if (alerts != null && alerts.containsKey(id)) alerts[id] = true;
  });

  ResidentUser _requireRole(UserRole role) {
    final account = user;
    if (account == null || account.role != role) {
      throw const DemoException('Sign in with the right account to continue.');
    }
    return account;
  }

  Future<T> _commit<T>(T Function(_DemoData) change) {
    final version = _sessionVersion;
    final operation = _pending.then((_) async {
      if (_disposed || version != _sessionVersion) {
        throw const DemoException(
          'Your session changed. Sign in and try again.',
        );
      }
      final next = _data.copy();
      final result = change(next);
      try {
        await _storage?.write(next.toJson());
      } on Exception {
        throw const DemoException('Could not save on this device. Try again.');
      }
      _data = next;
      refresh();
      return result;
    });
    _pending = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );
    return operation;
  }

  void refresh() {
    if (_disposed) return;
    _timer?.cancel();
    final time = now;
    DateTime? next;
    for (final notice in _data.notices.values) {
      if (notice.publishedAt == null) continue;
      for (final boundary in [notice.publishedAt, notice.expiresAt]) {
        if (boundary != null &&
            boundary.isAfter(time) &&
            (next == null || boundary.isBefore(next))) {
          next = boundary;
        }
      }
    }
    if (_watchClock && next != null) {
      _timer = Timer(next.difference(time), refresh);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

class _DemoData {
  final Map<String, ResidentUser> residents;
  final Map<String, Notice> notices;
  final Map<String, Map<String, bool>> alerts;

  _DemoData(this.residents, this.notices, this.alerts);

  factory _DemoData.seeded(DateTime now) => _DemoData(
    {DemoFixtures.residentPhone: DemoFixtures.resident},
    {for (final notice in DemoFixtures.notices(now)) notice.id: notice},
    {
      DemoFixtures.residentPhone: {
        '1': false,
        '2': false,
        '3': true,
        '4': true,
      },
    },
  );

  factory _DemoData.fromJson(Map<String, dynamic> json) => _DemoData(
    {
      for (final item in json['residents'] as List<dynamic>)
        if (ResidentUser.fromJson(item as Map<String, dynamic>)
            case final account)
          account.phone: account,
    },
    {
      for (final item in json['notices'] as List<dynamic>)
        if (Notice.fromJson(item as Map<String, dynamic>) case final notice)
          notice.id: notice,
    },
    (json['alerts'] as Map<String, dynamic>).map(
      (phone, entries) => MapEntry(
        phone,
        (entries as Map<String, dynamic>).cast<String, bool>(),
      ),
    ),
  );

  _DemoData copy() => _DemoData(
    Map.of(residents),
    Map.of(notices),
    alerts.map((phone, entries) => MapEntry(phone, Map.of(entries))),
  );

  Map<String, Object?> toJson() => {
    'residents': residents.values.map((resident) => resident.toJson()).toList(),
    'notices': notices.values.map((notice) => notice.toJson()).toList(),
    'alerts': alerts,
  };
}
