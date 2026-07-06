import '../domain/entities/call_log.dart';
import '../domain/entities/contact.dart';
import '../domain/entities/country.dart';

/// Static dummy data for MVP UI screens (no backend).
abstract final class DummyData {
  static const String displayName = 'أحمد محمد';
  static const String appVersion = '1.0.0';
  static const String dialerDisplayNumber = '501234567';
  static const String dialerContactName = 'محمد العتيبي';
  static const String unknownPhoneNumber = '+966501999888';

  static const List<Contact> recentSearches = [
    Contact(
      id: '1',
      name: 'محمد العتيبي',
      phoneNumber: '+966501234567',
      location: 'الرياض، المملكة العربية السعودية',
    ),
    Contact(
      id: '2',
      name: 'متصل مجهول',
      phoneNumber: '+12025550123',
      isSpam: true,
      spamReports: 12,
      location: 'غير معروف',
    ),
    Contact(
      id: '3',
      name: 'خالد الحربي',
      phoneNumber: '+966551112233',
      location: 'جدة، المملكة العربية السعودية',
    ),
  ];

  static const Contact contactDetailSample = Contact(
    id: '1',
    name: 'محمد العتيبي',
    phoneNumber: '+966501234567',
    location: 'الرياض، المملكة العربية السعودية',
  );

  static const Contact spamContactSample = Contact(
    id: '2',
    name: 'متصل مجهول',
    phoneNumber: '+12025550123',
    isSpam: true,
    spamReports: 12,
    location: 'غير معروف',
  );

  static const List<Contact> pickerContacts = [
    Contact(
      id: 'p1',
      name: 'سارة الأحمد',
      phoneNumber: '+966501111111',
    ),
    Contact(
      id: 'p2',
      name: 'فهد القحطاني',
      phoneNumber: '+966502222222',
    ),
    Contact(
      id: 'p3',
      name: 'نورة الشمري',
      phoneNumber: '+966503333333',
    ),
    Contact(
      id: 'p4',
      name: 'عبدالله الدوسري',
      phoneNumber: '+966504444444',
      isSpam: true,
    ),
  ];

  static const List<String> blockedNumbers = [
    '+966509998877',
    '+12025550999',
  ];

  static const int blockedCallsCount = 47;
  static const int autoBlockedCount = 38;
  static const int manuallyBlockedCount = 9;

  static const List<CallLog> spamCalls = [
    CallLog(
      id: 's1',
      contactName: 'متصل مجهول',
      phoneNumber: '+12025550123',
      isSpam: true,
      timeLabel: '10:30 ص',
      durationSeconds: 0,
      type: CallType.missed,
    ),
    CallLog(
      id: 's2',
      contactName: 'إعلانات تسويقية',
      phoneNumber: '+966509876543',
      isSpam: true,
      timeLabel: 'أمس',
      durationSeconds: 45,
      type: CallType.incoming,
    ),
  ];

  static const List<CallLog> recentCallLogs = [
    CallLog(
      id: 'r1',
      contactName: 'محمد العتيبي',
      phoneNumber: '+966501234567',
      timeLabel: '10:15 ص',
      durationSeconds: 125,
      type: CallType.incoming,
    ),
    CallLog(
      id: 'r2',
      contactName: 'متصل مجهول',
      phoneNumber: '+12025550123',
      isSpam: true,
      timeLabel: '9:40 ص',
      durationSeconds: 0,
      type: CallType.missed,
    ),
    CallLog(
      id: 'r3',
      contactName: 'خالد الحربي',
      phoneNumber: '+966551112233',
      timeLabel: 'أمس',
      durationSeconds: 310,
      type: CallType.outgoing,
    ),
  ];

  static const CallLog callDetailSample = CallLog(
    id: 'r1',
    contactName: 'محمد العتيبي',
    phoneNumber: '+966501234567',
    timeLabel: '١ يونيو ٢٠٢٦، 10:15 ص',
    durationSeconds: 125,
    type: CallType.incoming,
  );

  static const CallLog spamCallDetailSample = CallLog(
    id: 's1',
    contactName: 'متصل مجهول',
    phoneNumber: '+12025550123',
    isSpam: true,
    timeLabel: '١ يونيو ٢٠٢٦، 9:40 ص',
    durationSeconds: 0,
    type: CallType.missed,
    isBlocked: false,
  );

  static const List<(String section, List<CallLog> logs)> groupedRecentCalls = [
  (
    'اليوم',
    [
      CallLog(
        id: 'r1',
        contactName: 'محمد العتيبي',
        phoneNumber: '+966501234567',
        timeLabel: '10:15 ص',
        durationSeconds: 125,
        type: CallType.incoming,
      ),
      CallLog(
        id: 'r2',
        contactName: 'متصل مجهول',
        phoneNumber: '+12025550123',
        isSpam: true,
        timeLabel: '9:40 ص',
        durationSeconds: 0,
        type: CallType.missed,
      ),
    ],
  ),
  (
    'أمس',
    [
      CallLog(
        id: 'r3',
        contactName: 'خالد الحربي',
        phoneNumber: '+966551112233',
        timeLabel: '6:20 م',
        durationSeconds: 310,
        type: CallType.outgoing,
      ),
    ],
  ),
];

  static const Country defaultCountry = Country(
    id: 'SA',
    nameArabic: 'المملكة العربية السعودية',
    nameEnglish: 'Saudi Arabia',
    code: '+966',
    flag: '🇸🇦',
    isSelected: true,
  );

  static const List<Country> countries = [
    defaultCountry,
    Country(
      id: 'AE',
      nameArabic: 'الإمارات العربية المتحدة',
      nameEnglish: 'UAE',
      code: '+971',
      flag: '🇦🇪',
    ),
    Country(
      id: 'KW',
      nameArabic: 'الكويت',
      nameEnglish: 'Kuwait',
      code: '+965',
      flag: '🇰🇼',
    ),
    Country(
      id: 'EG',
      nameArabic: 'مصر',
      nameEnglish: 'Egypt',
      code: '+20',
      flag: '🇪🇬',
    ),
    Country(
      id: 'YE',
      nameArabic: 'اليمن',
      nameEnglish: 'Yemen',
      code: '+967',
      flag: '🇾🇪',
    ),
    Country(
      id: 'OM',
      nameArabic: 'عمان',
      nameEnglish: 'Oman',
      code: '+968',
      flag: '🇴🇲',
    ),
    Country(
      id: 'QA',
      nameArabic: 'قطر',
      nameEnglish: 'Qatar',
      code: '+974',
      flag: '🇶🇦',
    ),
    Country(
      id: 'BH',
      nameArabic: 'البحرين',
      nameEnglish: 'Bahrain',
      code: '+973',
      flag: '🇧🇭',
    ),
    Country(
      id: 'JO',
      nameArabic: 'الأردن',
      nameEnglish: 'Jordan',
      code: '+962',
      flag: '🇯🇴',
    ),
    Country(
      id: 'LB',
      nameArabic: 'لبنان',
      nameEnglish: 'Lebanon',
      code: '+961',
      flag: '🇱🇧',
    ),
  ];

  static const String selectedCountryDisplayName =
      'المملكة العربية السعودية (+966)';
}
