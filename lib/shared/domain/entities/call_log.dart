/// Domain entity mirroring iOS `CallLog` (UI-only / dummy data).
class CallLog {
  const CallLog({
    required this.id,
    required this.contactName,
    required this.phoneNumber,
    this.isSpam = false,
    required this.timeLabel,
    this.durationSeconds = 0,
    this.type = CallType.incoming,
    this.isBlocked = false,
  });

  final String id;
  final String contactName;
  final String phoneNumber;
  final bool isSpam;
  final String timeLabel;
  final int durationSeconds;
  final CallType type;
  final bool isBlocked;

  Map<String, dynamic> toJson() => {
        'id': id,
        'contactName': contactName,
        'phoneNumber': phoneNumber,
        'isSpam': isSpam,
        'timeLabel': timeLabel,
        'durationSeconds': durationSeconds,
        'type': type.name,
        'isBlocked': isBlocked,
      };

  factory CallLog.fromJson(Map<String, dynamic> json) => CallLog(
        id: json['id'] as String,
        contactName: json['contactName'] as String,
        phoneNumber: json['phoneNumber'] as String,
        isSpam: json['isSpam'] as bool? ?? false,
        timeLabel: json['timeLabel'] as String,
        durationSeconds: json['durationSeconds'] as int? ?? 0,
        type: CallType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => CallType.outgoing,
        ),
        isBlocked: json['isBlocked'] as bool? ?? false,
      );
}

enum CallType {
  incoming,
  outgoing,
  missed;

  String get arabicLabel => switch (this) {
        CallType.incoming => 'وارد',
        CallType.outgoing => 'صادر',
        CallType.missed => 'فائت',
      };
}
