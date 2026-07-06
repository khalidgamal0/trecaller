/// Country row for country picker UI (mirrors iOS `Country`).
class Country {
  const Country({
    required this.id,
    required this.nameArabic,
    required this.nameEnglish,
    required this.code,
    required this.flag,
    this.isSelected = false,
  });

  final String id;
  final String nameArabic;
  final String nameEnglish;
  final String code;
  final String flag;
  final bool isSelected;

  /// e.g. "🇸🇦 المملكة العربية السعودية (+966)"
  String get displayName => '$flag $nameArabic ($code)';
}
