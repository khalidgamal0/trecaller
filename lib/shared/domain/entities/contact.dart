/// Domain entity mapping the `search_contacts_advanced` RPC result columns.
class Contact {
  const Contact({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.isSpam = false,
    this.location,
    this.spamReports = 0,
    this.isBlocked = false,
    this.alternativeNames = const [],
    this.nameCount = 0,
    this.spamScore = 0,
    this.isVerified = false,
    this.carrier,
    this.matchType,
  });

  final String id;
  final String name;
  final String phoneNumber;
  final bool isSpam;
  final String? location;
  final int spamReports;
  final bool isBlocked;
  final List<String> alternativeNames;
  final int nameCount;
  final int spamScore;
  final bool isVerified;
  final String? carrier;
  final String? matchType;

  factory Contact.fromJson(Map<String, dynamic> json) {
    final spamScore =
        (json['spam_score'] ?? json['result_spam_score'] ?? 0) as int;

    return Contact(
      id: (json['id'] ?? json['result_id'] ?? '') as String,
      phoneNumber:
          (json['phone_number'] ?? json['result_phone_number'] ?? '') as String,
      name: (json['primary_name'] ??
              json['result_primary_name'] ??
              json['phone_number'] ??
              json['result_phone_number'] ??
              'Unknown') as String,
      isSpam: spamScore > 5,
      spamReports: spamScore,
      alternativeNames: List<String>.from(
        json['alternative_names'] ??
            json['result_alternative_names'] ??
            [],
      ),
      nameCount: (json['name_count'] ?? json['result_name_count'] ?? 0) as int,
      spamScore: spamScore,
      isVerified:
          (json['is_verified'] ?? json['result_is_verified'] ?? false) as bool,
      carrier: (json['carrier'] ?? json['result_carrier'] ?? '') as String?,
      matchType:
          (json['match_type'] ?? json['result_match_type'] ?? '') as String?,
    );
  }
}
