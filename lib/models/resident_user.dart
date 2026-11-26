enum UserRole { resident, administrator }

class Panchayat {
  final String id;
  final String name;
  final String location;
  final Map<String, String> villages;

  const Panchayat(this.id, this.name, this.location, this.villages);

  String villageLabel(String? villageId) => villageId == null
      ? 'All villages'
      : villages[villageId] ?? 'Unknown village';
}

class AlertPreferences {
  final bool normalApp;
  final bool normalSms;
  final bool importantApp;
  final bool importantSms;

  const AlertPreferences({
    this.normalApp = true,
    this.normalSms = false,
    this.importantApp = true,
    this.importantSms = true,
  });

  AlertPreferences.fromJson(Map<String, dynamic> json)
    : normalApp = json['normalApp'] as bool? ?? true,
      normalSms = json['normalSms'] as bool? ?? false,
      importantApp = json['importantApp'] as bool? ?? true,
      importantSms = json['importantSms'] as bool? ?? true;

  Map<String, bool> toJson() => {
    'normalApp': normalApp,
    'normalSms': normalSms,
    'importantApp': importantApp,
    'importantSms': importantSms,
  };

  bool get anyApp => normalApp || importantApp;
  bool get anySms => normalSms || importantSms;
}

class ResidentUser {
  final String name;
  final String phone;
  final String panchayatId;
  final String? villageId;
  final UserRole role;
  final String preferredLanguage;
  final AlertPreferences alerts;

  const ResidentUser({
    required this.name,
    required this.phone,
    required this.panchayatId,
    this.villageId,
    this.role = UserRole.resident,
    this.preferredLanguage = 'English',
    this.alerts = const AlertPreferences(),
  });

  ResidentUser copyWith({
    String? name,
    String? language,
    AlertPreferences? alerts,
  }) => ResidentUser(
    name: name ?? this.name,
    phone: phone,
    panchayatId: panchayatId,
    villageId: villageId,
    role: role,
    preferredLanguage: language ?? preferredLanguage,
    alerts: alerts ?? this.alerts,
  );

  // Only residents are written to disk. Administrator membership comes from fixtures.
  ResidentUser.fromJson(Map<String, dynamic> json)
    : name = json['name'] as String,
      phone = json['phone'] as String,
      panchayatId = json['panchayat'] as String,
      villageId = json['village'] as String,
      role = UserRole.resident,
      preferredLanguage = json['language'] as String? ?? 'English',
      alerts = AlertPreferences.fromJson(
        json['alerts'] as Map<String, dynamic>? ?? const {},
      );

  Map<String, Object?> toJson() => {
    'name': name,
    'phone': phone,
    'panchayat': panchayatId,
    'village': villageId,
    'language': preferredLanguage,
    'alerts': alerts.toJson(),
  };
}
