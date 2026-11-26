import 'dart:math';

import '../../models/resident_user.dart';

class DemoException implements Exception {
  final String message;
  const DemoException(this.message);
}

class MockAuthService {
  final DateTime Function() _now;
  final String Function() _generateCode;
  _Challenge? _challenge;
  _Challenge? _verified;

  MockAuthService(this._now, {String Function()? generateCode})
    : _generateCode = generateCode ?? _randomCode;

  static String _randomCode() =>
      Random.secure().nextInt(10000).toString().padLeft(4, '0');

  static String? normalizePhone(String raw) {
    final phone = raw.replaceAll(RegExp(r'[\s()-]'), '');
    final number = phone.startsWith('+91') ? phone.substring(3) : phone;
    return RegExp(r'^[6-9][0-9]{9}$').hasMatch(number) ? number : null;
  }

  String requestCode(String raw, UserRole role) {
    clear();
    final phone = normalizePhone(raw);
    if (phone == null) {
      throw const DemoException('Enter a valid 10-digit demo mobile number.');
    }
    final code = _generateCode();
    _challenge = _Challenge(
      phone,
      role,
      code,
      _now().add(const Duration(minutes: 5)),
    );
    return code;
  }

  String verify(String code, UserRole role) {
    final challenge = _challenge;
    if (challenge == null ||
        challenge.role != role ||
        !_now().isBefore(challenge.deadline)) {
      clear();
      throw const DemoException('Request a new demo code to continue.');
    }
    if (challenge.code != code) {
      challenge.attempts++;
      if (challenge.attempts >= 5) {
        clear();
        throw const DemoException(
          'Too many attempts. Request a new demo code.',
        );
      }
      throw const DemoException('That code did not match. Try again.');
    }
    _challenge = null;
    _verified = challenge;
    return challenge.phone;
  }

  String verifiedResidentPhone() {
    final verified = _verified;
    if (verified == null ||
        verified.role != UserRole.resident ||
        !_now().isBefore(verified.deadline)) {
      clear();
      throw const DemoException(
        'Verification expired. Return to sign in and request a new code.',
      );
    }
    return verified.phone;
  }

  bool get hasVerifiedResident {
    final verified = _verified;
    return verified != null &&
        verified.role == UserRole.resident &&
        _now().isBefore(verified.deadline);
  }

  void clear() {
    _challenge = null;
    _verified = null;
  }
}

class _Challenge {
  final String phone;
  final UserRole role;
  final String code;
  final DateTime deadline;
  int attempts = 0;

  _Challenge(this.phone, this.role, this.code, this.deadline);
}
