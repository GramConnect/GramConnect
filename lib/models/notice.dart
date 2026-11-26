enum NoticePriority {
  normal('Normal'),
  important('Important'),
  emergency('Emergency');

  final String label;
  const NoticePriority(this.label);
}

enum NoticeStatus {
  active('Active'),
  expired('Expired'),
  draft('Draft'),
  scheduled('Scheduled');

  final String label;
  const NoticeStatus(this.label);
}

class Notice {
  final String id;
  final String title;
  final String description;
  final String category;
  final NoticePriority priority;
  final String panchayatId;
  final String? villageId;
  final DateTime? publishedAt;
  final DateTime? plannedPublication;

  /// Exclusive deadline. Date-only deadlines use midnight following the last valid day.
  final DateTime? expiresAt;
  final bool appAlert;
  final bool smsAlert;

  const Notice({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.panchayatId,
    this.villageId,
    this.publishedAt,
    this.plannedPublication,
    this.expiresAt,
    this.appAlert = true,
    this.smsAlert = false,
  });

  NoticeStatus statusAt(DateTime now) {
    final publication = publishedAt;
    if (publication == null) return NoticeStatus.draft;
    if (publication.isAfter(now)) return NoticeStatus.scheduled;
    if (expiresAt case final expiry? when !now.isBefore(expiry)) {
      return NoticeStatus.expired;
    }
    return NoticeStatus.active;
  }

  String get alertChannels => switch ((appAlert, smsAlert)) {
    (true, true) => 'In-app alert + SMS requested',
    (true, false) => 'In-app alert',
    (false, true) => 'SMS requested',
    (false, false) => 'Notice board only',
  };

  Notice.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      description = json['description'] as String,
      category = json['category'] as String,
      priority = NoticePriority.values.byName(json['priority'] as String),
      panchayatId = json['panchayat'] as String,
      villageId = json['village'] as String?,
      publishedAt = DateTime.tryParse(json['published'] as String? ?? ''),
      plannedPublication = DateTime.tryParse(json['planned'] as String? ?? ''),
      expiresAt = DateTime.tryParse(json['expiry'] as String? ?? ''),
      appAlert = json['app'] as bool,
      smsAlert = json['sms'] as bool;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'priority': priority.name,
    'panchayat': panchayatId,
    'village': villageId,
    'published': publishedAt?.toIso8601String(),
    'planned': plannedPublication?.toIso8601String(),
    'expiry': expiresAt?.toIso8601String(),
    'app': appAlert,
    'sms': smsAlert,
  };
}
