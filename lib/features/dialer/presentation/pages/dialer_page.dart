import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../services/blocking_service.dart';
import '../../../../services/whatsapp_service.dart';
import '../../../../shared/domain/entities/call_log.dart';
import '../../../../shared/domain/entities/contact.dart';
import '../../../search/presentation/providers/search_providers.dart';
import '../../../search/presentation/widgets/country_picker_sheet.dart';

const _countryDigitLengths = <String, int>{
  'YE': 9,
  'SA': 9,
  'OM': 8,
  'AE': 9,
  'EG': 10,
  'QA': 8,
  'BH': 8,
  'KW': 8,
  'JO': 9,
  'LB': 8,
};

const _keypad = [
  ('1', ''),
  ('2', 'ABC'),
  ('3', 'DEF'),
  ('4', 'GHI'),
  ('5', 'JKL'),
  ('6', 'MNO'),
  ('7', 'PQRS'),
  ('8', 'TUV'),
  ('9', 'WXYZ'),
  ('*', ''),
  ('0', '+'),
  ('#', ''),
];

class DialerPage extends ConsumerStatefulWidget {
  const DialerPage({super.key});

  @override
  ConsumerState<DialerPage> createState() => _DialerPageState();
}

class _DialerPageState extends ConsumerState<DialerPage> {
  final _numberController = TextEditingController();
  bool _showResult = false;
  Contact? _resolvedContact;

  bool _isDropdownOpen = false;
  final _headerKey = GlobalKey();
  final _stackKey = GlobalKey();
  double _dropdownTop = 0;

  // ---- Local data (mirrors iOS DataManager) ----
  Map<String, String> _localContactCache = {};
  Map<String, int> _spamDatabase = {};
  Set<String> _blockedNumbers = {};
  String? _clipboardNumber;
  String? _localContactName;
  bool _isSpam = false;
  int _spamReports = 0;

  @override
  void initState() {
    super.initState();
    _numberController.addListener(_onNumberChanged);
    _initLocalData();
  }

  Future<void> _initLocalData() async {
    final prefs = await SharedPreferences.getInstance();

    final contactsJson = prefs.getString('localContactCache');
    if (contactsJson != null) {
      final decoded = jsonDecode(contactsJson) as List<dynamic>;
      _localContactCache = Map.fromEntries(
        decoded.map((e) => MapEntry(e['phone'] as String, e['name'] as String)),
      );
    }

    final spamJson = prefs.getString('spamDatabase');
    if (spamJson != null) {
      _spamDatabase = Map<String, int>.from(
        (jsonDecode(spamJson) as Map<String, dynamic>).map(
          (k, v) => MapEntry(k, (v as num).toInt()),
        ),
      );
    }

    final blocked = prefs.getStringList('blockedNumbers');
    if (blocked != null) {
      _blockedNumbers = blocked.toSet();
    }

    await _checkClipboard();
  }

  @override
  void dispose() {
    _numberController.removeListener(_onNumberChanged);
    _numberController.dispose();
    super.dispose();
  }

  void _onNumberChanged() {
    final digitsOnly = _numberController.text.replaceAll(RegExp(r'\D'), '');
    final country = ref.read(selectedCountryProvider);
    final expectedLength = _countryDigitLengths[country.id];

    if (_isDropdownOpen) {
      setState(() => _isDropdownOpen = false);
    }

    _performLocalLookup();

    if (expectedLength != null && digitsOnly.length == expectedLength) {
      _triggerSearch(digitsOnly);
    } else {
      setState(() {
        _showResult = false;
        _resolvedContact = null;
      });
    }
  }

  Future<void> _triggerSearch(String digits) async {
    final country = ref.read(selectedCountryProvider);
    final code = country.code.replaceAll('+', '');
    final fullNumber = '+$code$digits';

    ref.read(searchQueryProvider.notifier).set(fullNumber);
    ref.read(isSearchLoadingProvider.notifier).update(true);
    ref.read(searchResultsProvider.notifier).update([]);

    setState(() {
      _showResult = true;
      _resolvedContact = null;
    });

    try {
      final service = ref.read(searchServiceProvider);
      final results = await service.searchContactsAdvanced(
        query: fullNumber,
        countryId: country.id,
      );
      ref.read(searchResultsProvider.notifier).update(results);

      if (mounted) {
        setState(() {
          _resolvedContact = results.isNotEmpty ? results.first : null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _resolvedContact = null);
      }
    } finally {
      if (mounted) {
        ref.read(isSearchLoadingProvider.notifier).update(false);
      }
    }
  }

  void _onKeyTap(String value) {
    if (value == '*' || value == '#') {
      _numberController.text += value;
      return;
    }
    _numberController.text += value;
  }

  void _onBackspace() {
    if (_numberController.text.isNotEmpty) {
      _numberController.text = _numberController.text
          .substring(0, _numberController.text.length - 1);
    }
  }

  void _showCountryPicker() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const CountryPickerSheet(),
    );
  }

  void _onDropdownToggle() {
    if (_isDropdownOpen) {
      setState(() => _isDropdownOpen = false);
      return;
    }
    final headerBox =
        _headerKey.currentContext?.findRenderObject() as RenderBox?;
    final stackBox =
        _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (headerBox != null && stackBox != null) {
      final localPos =
          stackBox.globalToLocal(headerBox.localToGlobal(Offset.zero));
      setState(() {
        _dropdownTop = localPos.dy + headerBox.size.height + 8;
        _isDropdownOpen = true;
      });
    }
  }

  // ---------------------------------------------------------------------------
  // Local lookup helpers (iOS DataManager mirror)
  // ---------------------------------------------------------------------------

  String _formatToE164(String digits) {
    final country = ref.read(selectedCountryProvider);
    final code = country.code.replaceAll('+', '');
    return '+$code$digits';
  }

  void _performLocalLookup() {
    final raw = _numberController.text;
    final digits = raw.replaceAll(RegExp(r'[^\d+]'), '');
    if (digits.isEmpty) {
      _clearLocalResult();
      return;
    }
    final e164 = digits.startsWith('+') ? digits : _formatToE164(digits);

    final name = _localContactCache[e164];
    final reports = _spamDatabase[e164] ?? 0;
    setState(() {
      _localContactName = name;
      _isSpam = reports >= 5;
      _spamReports = reports;
    });
  }

  void _clearLocalResult() {
    setState(() {
      _localContactName = null;
      _isSpam = false;
      _spamReports = 0;
    });
  }

  // ---------------------------------------------------------------------------
  // Clipboard check
  // ---------------------------------------------------------------------------

  Future<void> _checkClipboard() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text?.trim();
      if (text == null || text.isEmpty) return;
      final digits = text.replaceAll(RegExp(r'[^\d+]'), '');
      if (digits.length >= 7) {
        setState(() => _clipboardNumber = digits);
      }
    } catch (_) {}
  }

  void _applyClipboardNumber() {
    if (_clipboardNumber != null) {
      _numberController.text = _clipboardNumber!;
      setState(() => _clipboardNumber = null);
    }
  }

  void _dismissClipboardChip() {
    setState(() => _clipboardNumber = null);
  }

  // ---------------------------------------------------------------------------
  // Call action with logging
  // ---------------------------------------------------------------------------

  Future<void> _makeCallWithLogging() async {
    final number = _numberController.text.trim();
    if (number.isEmpty) return;

    await _logCall(number);

    final uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _logCall(String number) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('callLogs');
    final logs = raw != null
        ? (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>()
        : <Map<String, dynamic>>[];

    final localName = _localContactCache[number];
    final now = DateTime.now();
    final timeLabel =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    logs.insert(
      0,
      CallLog(
        id: now.millisecondsSinceEpoch.toString(),
        contactName: localName ?? number,
        phoneNumber: number,
        isSpam: _isSpam,
        timeLabel: timeLabel,
        type: CallType.outgoing,
      ).toJson(),
    );

    await prefs.setString('callLogs', jsonEncode(logs));
  }

  void _showCallOptions() {
    final number = _numberController.text.trim();
    if (number.isEmpty) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CallOptionTile(
                icon: Icons.phone,
                label: 'مكالمة صوتية',
                color: Colors.green,
                onTap: () {
                  Navigator.pop(ctx);
                  _makeCallWithLogging();
                },
              ),
              _CallOptionTile(
                icon: Icons.message_outlined,
                label: 'إرسال رسالة نصية',
                color: Colors.blue,
                onTap: () {
                  Navigator.pop(ctx);
                  final uri = Uri(scheme: 'sms', path: number);
                  launchUrl(uri);
                },
              ),
              _CallOptionTile(
                icon: Icons.chat_bubble_outline,
                label: 'مشاركة عبر واتساب',
                color: const Color(0xFF25D366),
                onTap: () {
                  Navigator.pop(ctx);
                  WhatsAppService.open(
                    phoneNumber: number,
                    context: context,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Report Spam
  // ---------------------------------------------------------------------------

  void _reportSpam() {
    final theme = Theme.of(context);
    final number = _numberController.text.trim();
    if (number.isEmpty) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        title: Text('تبليغ عن سبام', style: TextStyle(color: theme.colorScheme.onSurface)),
        content: Text(
          'هل تريد الإبلاغ عن الرقم $number كرقم مزعج؟',
          style: TextStyle(color: theme.colorScheme.onSurface),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final reports = await BlockingService.reportOnly(number);
                setState(() {
                  _spamDatabase[number] = reports;
                  _isSpam = reports >= 5;
                  _spamReports = reports;
                });
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم الإبلاغ عن الرقم')),
                  );
                }
              } catch (_) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('فشل الإبلاغ، حاول مرة أخرى')),
                  );
                }
              }
            },
            child: Text('تبليغ', style: TextStyle(color: theme.colorScheme.primary)),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Block Number
  // ---------------------------------------------------------------------------

  void _blockOrUnblockNumber() {
    final theme = Theme.of(context);
    final number = _numberController.text.trim();
    if (number.isEmpty) return;

    final isBlocked = _blockedNumbers.contains(number);

    if (isBlocked) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: theme.colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          title: Text('إلغاء حظر الرقم', style: TextStyle(color: theme.colorScheme.onSurface)),
          content: Text(
            'هل تريد إلغاء حظر الرقم $number؟',
            style: TextStyle(color: theme.colorScheme.onSurface),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('إلغاء', style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await BlockingService.unblock(number);
                  setState(() {
                    _blockedNumbers.remove(number);
                  });
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم إلغاء الحظر من النظام'),
                      ),
                    );
                  }
                } catch (_) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('فشل إلغاء الحظر')),
                    );
                  }
                }
              },
              child: Text('إلغاء الحظر', style: TextStyle(color: theme.colorScheme.primary)),
            ),
          ],
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: theme.colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          title: Text('حظر وتبليغ', style: TextStyle(color: theme.colorScheme.onSurface)),
          content: Text(
            'هل تريد حظر الرقم $number والتبليغ عنه كرقم مزعج؟',
            style: TextStyle(color: theme.colorScheme.onSurface),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('إلغاء', style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await BlockingService.blockAndReport(number);
                  setState(() {
                    _blockedNumbers.add(number);
                  });
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'تم الحظر على مستوى النظام والتبليغ بنجاح',
                        ),
                      ),
                    );
                  }
                } catch (_) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('فشل الحظر، حاول مرة أخرى')),
                    );
                  }
                }
              },
              child: Text('حظر وتبليغ', style: TextStyle(color: theme.colorScheme.primary)),
            ),
          ],
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // 0-key long press
  // ---------------------------------------------------------------------------

  void _onLongPressZero() {
    HapticFeedback.heavyImpact();
    _numberController.text = '+';
  }

  bool get _hasDropdownContent {
    final c = _resolvedContact;
    return c != null &&
        (c.alternativeNames.isNotEmpty || c.spamScore > 0 || c.isVerified);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final country = ref.watch(selectedCountryProvider);
    final isLoading = ref.watch(isSearchLoadingProvider);
    final rawNumber = _numberController.text;
    final String? displayNumber = rawNumber.isNotEmpty
        ? () {
            // KSA visual formatter — display only, controller is untouched.
            final isKsa = country.code.replaceAll('+', '') == '966';
            if (isKsa && rawNumber.startsWith('5') && !rawNumber.startsWith('05')) {
              return '0$rawNumber';
            }
            return rawNumber;
          }()
        : null;

    return Scaffold(
      backgroundColor: theme.brightness == Brightness.dark
          ? AppColors.darkScaffold
          : AppColors.offWhite,
      body: SafeArea(
        child: Stack(
          key: _stackKey,
          children: [
            Column(
              children: [
                const SizedBox(height: 8),
                _CountrySelector(
                  countryFlag: country.flag,
                  countryName: country.nameArabic,
                  onTap: _showCountryPicker,
                ),
                if (_clipboardNumber != null)
                  _ClipboardPasteChip(
                    number: _clipboardNumber!,
                    onPaste: _applyClipboardNumber,
                    onDismiss: _dismissClipboardChip,
                  ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: _NumberDisplay(
                      headerKey: _headerKey,
                      number: displayNumber,
                      resolvedContact: _resolvedContact,
                      isLoading: isLoading,
                      showResult: _showResult,
                      isDropdownOpen: _isDropdownOpen,
                      hasDropdownContent: _hasDropdownContent,
                      onDropdownToggle: _onDropdownToggle,
                      isSpam: _isSpam,
                      spamReports: _spamReports,
                      localContactName: _localContactName,
                    ),
                  ),
                ),
                if (rawNumber.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  _ContactActions(
                    onCall: _makeCallWithLogging,
                    onReportSpam: _reportSpam,
                    onBlock: _blockOrUnblockNumber,
                    isBlocked: _blockedNumbers.contains(rawNumber),
                    onWhatsApp: () => WhatsAppService.open(
                          phoneNumber: rawNumber,
                          context: context,
                        ),
                  ),
                  const SizedBox(height: 30),
                ],
                _KeypadGrid(
                  onKeyTap: _onKeyTap,
                  onLongPressZero: _onLongPressZero,
                ),
                const SizedBox(height: 12),
                _ActionRow(
                  onBackspace: _onBackspace,
                  showBackspace: rawNumber.isNotEmpty,
                  phoneNumber: rawNumber,
                  onWhatsApp: rawNumber.isNotEmpty
                      ? () => WhatsAppService.open(
                            phoneNumber: rawNumber,
                            context: context,
                          )
                      : null,
                  onCall: _makeCallWithLogging,
                  onCallLongPress: _showCallOptions,
                ),
                const SizedBox(height: 16),
              ],
            ),
            if (_isDropdownOpen && _resolvedContact != null)
              Positioned(
                top: _dropdownTop,
                left: 24,
                right: 24,
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(14),
                  child: _ResultDropdown(contact: _resolvedContact!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Country Selector
// ---------------------------------------------------------------------------

class _CountrySelector extends StatelessWidget {
  const _CountrySelector({
    required this.countryFlag,
    required this.countryName,
    required this.onTap,
  });

  final String countryFlag;
  final String countryName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(countryFlag, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 6),
              Text(
                countryName,
                style: AppTextStyles.subheadline(
                  color: theme.colorScheme.onSurface,
                  weight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Number Display + Inline Result
// ---------------------------------------------------------------------------

class _NumberDisplay extends StatelessWidget {
  const _NumberDisplay({
    required this.headerKey,
    required this.number,
    required this.resolvedContact,
    required this.isLoading,
    required this.showResult,
    required this.isDropdownOpen,
    required this.hasDropdownContent,
    required this.onDropdownToggle,
    this.isSpam = false,
    this.spamReports = 0,
    this.localContactName,
  });

  final GlobalKey headerKey;
  final String? number;
  final Contact? resolvedContact;
  final bool isLoading;
  final bool showResult;
  final bool isDropdownOpen;
  final bool hasDropdownContent;
  final VoidCallback onDropdownToggle;
  final bool isSpam;
  final int spamReports;
  final String? localContactName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showAsUnknown =
        showResult && resolvedContact == null && number != null;
    final showAsLocalOnly =
        !showResult && number != null && localContactName != null;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 80),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showResult && isLoading)
              _InlineLoading()
            else if (showResult && resolvedContact != null)
              _InlineResult(
                headerKey: headerKey,
                contact: resolvedContact!,
                isDropdownOpen: isDropdownOpen,
                hasDropdownContent: hasDropdownContent,
                onDropdownToggle: onDropdownToggle,
              )
            else if (showAsUnknown)
              _UnknownState(
                number: number!,
                isSpam: isSpam,
                spamReports: spamReports,
                localName: localContactName,
              )
            else if (showAsLocalOnly)
              _UnknownState(
                number: number!,
                isSpam: isSpam,
                spamReports: spamReports,
                localName: localContactName,
              )
            else if (number != null)
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  number!,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 36,
                    fontWeight: FontWeight.w300,
                    color: theme.colorScheme.onSurface,
                  ),
                  locale: const Locale('en', 'US'),
                  textAlign: TextAlign.center,
                ),
              )
            else
              Text(
                'اضغط الأرقام للاتصال',
                style: AppTextStyles.subheadline(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _UnknownState extends StatelessWidget {
  const _UnknownState({
    required this.number,
    this.isSpam = false,
    this.spamReports = 0,
    this.localName,
  });

  final String number;
  final bool isSpam;
  final int spamReports;
  final String? localName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spamColor = AppColors.danger;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            number,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 36,
              fontWeight: FontWeight.w300,
              color: theme.colorScheme.onSurface,
            ),
            locale: const Locale('en', 'US'),
            textAlign: TextAlign.center,
          ),
        ),
        if (isSpam) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.warning_amber_rounded, size: 14, color: spamColor),
              const SizedBox(width: 4),
              Text(
                'محتمل أن يكون سبام ($spamReports بلاغ)',
                style: AppTextStyles.caption(
                  color: spamColor,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 4),
        Text(
          localName ?? 'رقم غير معروف',
          style: AppTextStyles.subheadline(
            color: localName != null
                ? theme.colorScheme.onSurface
                : theme.colorScheme.onSurfaceVariant,
            weight: localName != null ? FontWeight.w500 : FontWeight.normal,
          ),
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _InlineLoading extends StatelessWidget {
  const _InlineLoading();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'جاري البحث...',
          style: AppTextStyles.footnote(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _InlineResult extends StatelessWidget {
  const _InlineResult({
    required this.headerKey,
    required this.contact,
    required this.isDropdownOpen,
    required this.hasDropdownContent,
    required this.onDropdownToggle,
  });

  final GlobalKey headerKey;
  final Contact contact;
  final bool isDropdownOpen;
  final bool hasDropdownContent;
  final VoidCallback onDropdownToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = contact;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          key: headerKey,
          onTap: hasDropdownContent ? onDropdownToggle : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  c.name,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
              if (c.isVerified) ...[
                const SizedBox(width: 4),
                Icon(Icons.verified, size: 18, color: theme.colorScheme.primary),
              ],
              if (hasDropdownContent) ...[
                const SizedBox(width: 4),
                Icon(
                  isDropdownOpen
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            c.phoneNumber,
            style: AppTextStyles.caption(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            locale: const Locale('en', 'US'),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _ResultDropdown extends StatelessWidget {
  const _ResultDropdown({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final c = contact;

    Widget inner = Container(
      padding: const EdgeInsets.all(14),
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(isDark ? 12.5 : 14),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (c.alternativeNames.isNotEmpty) ...[
            Text(
              'أسماء بديلة',
              style: AppTextStyles.caption2(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            for (final name in c.alternativeNames)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      name,
                      style: AppTextStyles.subheadline(
                        color: theme.colorScheme.onSurface,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              Icon(
                c.isSpam ? Icons.report_outlined : Icons.shield_outlined,
                size: 14,
                color: c.isSpam
                    ? AppColors.danger
                    : theme.colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                c.isSpam
                    ? 'مزعج • تم الإبلاغ ${c.spamReports} مرة'
                    : 'رقم آمن',
                style: AppTextStyles.caption(
                  color: c.isSpam
                      ? AppColors.danger
                      : theme.colorScheme.primary,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (c.carrier != null && c.carrier!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.signal_cellular_alt_outlined,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  'شبكة الاتصال: ${c.carrier}',
                  style: AppTextStyles.caption(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
          if (c.matchType != null && c.matchType!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.compare_arrows,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  'نوع التطابق: ${_matchTypeLabel(c.matchType!)}',
                  style: AppTextStyles.caption(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );

    if (isDark) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            colors: AppColors.neonGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(1.5),
        child: inner,
      );
    }

    return inner;
  }

  String _matchTypeLabel(String matchType) {
    switch (matchType) {
      case 'exact_phone':
        return 'تطابق رقم';
      case 'exact_name':
        return 'تطابق اسم';
      case 'fuzzy_name':
        return 'تشابه اسم';
      default:
        return matchType;
    }
  }
}

// ---------------------------------------------------------------------------
// 3x4 Keypad Grid
// ---------------------------------------------------------------------------

class _KeypadGrid extends StatelessWidget {
  const _KeypadGrid({
    required this.onKeyTap,
    this.onLongPressZero,
  });

  final void Function(String value) onKeyTap;
  final VoidCallback? onLongPressZero;

  static const _keyColors = <String, Color>{
    '1': Color(0xFF00E5FF),
    '2': Color(0xFF448AFF),
    '3': Color(0xFF00E676),
    '4': Color(0xFFFFD740),
    '5': Color(0xFFFF6D00),
    '6': Color(0xFFFF5252),
    '7': Color(0xFFCE93D8),
    '8': Color(0xFFFF2D95),
    '9': Color(0xFF00BCD4),
    '*': Color(0xFFB0BEC5),
    '0': Color(0xFFCFD8DC),
    '#': Color(0xFFB0BEC5),
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: List.generate(4, (row) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: List.generate(3, (col) {
                final index = row * 3 + col;
                final data = _keypad[index];
                final isZero = data.$1 == '0';
                return Expanded(
                  child: Center(
                    child: _DialKey(
                      number: data.$1,
                      letters: data.$2,
                      neonColor: _keyColors[data.$1]!,
                      onTap: () => onKeyTap(data.$1),
                      onLongPress: isZero ? onLongPressZero : null,
                    ),
                  ),
                );
              }),
            ),
          );
        }),
        ),
      ),
    );
  }
}

class _DialKey extends StatefulWidget {
  const _DialKey({
    required this.number,
    required this.letters,
    required this.neonColor,
    required this.onTap,
    this.onLongPress,
  });

  final String number;
  final String letters;
  final Color neonColor;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  State<_DialKey> createState() => _DialKeyState();
}

class _DialKeyState extends State<_DialKey> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final content = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.number,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 30,
              fontWeight: FontWeight.w300,
              color: theme.colorScheme.onSurface,
            ),
          ),
          if (widget.letters.isNotEmpty)
            Text(
              widget.letters,
              style: AppTextStyles.caption2(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );

    if (isDark) {
      final c = widget.neonColor;
      return GestureDetector(
        onTapDown: (_) => setState(() => _isHovered = true),
        onTapUp: (_) {
          setState(() => _isHovered = false);
          HapticFeedback.lightImpact();
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isHovered = false),
        onLongPress: widget.onLongPress != null
            ? () {
                HapticFeedback.heavyImpact();
                widget.onLongPress!();
              }
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _isHovered
                ? AppColors.darkSurfaceContainer
                : AppColors.darkSurfaceContainer,
            border: Border.all(color: c, width: 2),
            boxShadow: [
              BoxShadow(
                color: c.withValues(alpha: 0.6),
                blurRadius: 12,
                spreadRadius: 1,
              ),
            ],
          ),
          child: content,
        ),
      );
    }

    return SizedBox(
      width: 72,
      height: 72,
      child: Material(
        color: theme.colorScheme.surfaceContainerHighest,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onTap();
          },
          onLongPress: widget.onLongPress != null
              ? () {
                  HapticFeedback.heavyImpact();
                  widget.onLongPress!();
                }
              : null,
          child: content,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom Action Row (backspace + call button)
// ---------------------------------------------------------------------------

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.onBackspace,
    required this.showBackspace,
    required this.phoneNumber,
    this.onWhatsApp,
    this.onCall,
    this.onCallLongPress,
  });

  final VoidCallback onBackspace;
  final bool showBackspace;
  final String phoneNumber;
  final VoidCallback? onWhatsApp;
  final VoidCallback? onCall;
  final VoidCallback? onCallLongPress;

  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: showBackspace
                ? Material(
                    color: Colors.transparent,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onBackspace,
                      child: Icon(
                        Icons.backspace_outlined,
                        size: 26,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.54),
                      ),
                    ),
                  )
                : null,
          ),
          const Spacer(),
          Material(
            color: phoneNumber.isEmpty
                ? theme.colorScheme.onSurfaceVariant
                : Colors.green,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: phoneNumber.isNotEmpty ? onCall : null,
              onLongPress: phoneNumber.isNotEmpty ? onCallLongPress : null,
              child: const SizedBox(
                width: 72,
                height: 72,
                child: Icon(Icons.phone, color: Colors.white, size: 28),
              ),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: 72,
            height: 72,
            child: onWhatsApp != null
                ? Material(
                    color: const Color(0xFF25D366),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onWhatsApp,
                      child: const SizedBox(
                        width: 72,
                        height: 72,
                        child: Icon(
                          Icons.chat_bubble_outline,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Clipboard Paste Chip
// ---------------------------------------------------------------------------

class _ClipboardPasteChip extends StatelessWidget {
  const _ClipboardPasteChip({
    required this.number,
    required this.onPaste,
    required this.onDismiss,
  });

  final String number;
  final VoidCallback onPaste;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Material(
        borderRadius: BorderRadius.circular(20),
        color: theme.colorScheme.primary.withValues(alpha: 0.1),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onPaste,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.content_paste_go,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'لصق من الحافظة: $number',
                    style: AppTextStyles.footnote(
                      color: theme.colorScheme.primary,
                      weight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                GestureDetector(
                  onTap: onDismiss,
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Persistent Contact Action Buttons
// ---------------------------------------------------------------------------

class _ContactActions extends StatelessWidget {
  const _ContactActions({
    required this.onCall,
    required this.onReportSpam,
    required this.onBlock,
    required this.onWhatsApp,
    this.isBlocked = false,
  });

  final VoidCallback onCall;
  final VoidCallback onReportSpam;
  final VoidCallback onBlock;
  final VoidCallback onWhatsApp;
  final bool isBlocked;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: _ActionChip(
              icon: Icons.phone,
              label: 'مكالمة',
              color: Colors.green,
              onTap: onCall,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ActionChip(
              icon: Icons.report_outlined,
              label: 'تبليغ',
              color: AppColors.danger,
              onTap: onReportSpam,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ActionChip(
              icon: isBlocked ? Icons.check_circle_outline : Icons.block,
              label: isBlocked ? 'تم الحظر' : 'حظر',
              color: isBlocked ? Colors.orange : AppColors.danger,
              onTap: onBlock,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ActionChip(
              icon: Icons.chat_bubble_outline,
              label: 'واتساب',
              color: const Color(0xFF25D366),
              onTap: onWhatsApp,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final chipContent = Material(
      color: isDark ? AppColors.darkCard : color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (isDark) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: AppColors.neonGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(1.5),
        child: chipContent,
      );
    }

    return chipContent;
  }
}

// ---------------------------------------------------------------------------
// Call Option Tile (used in the long-press call options sheet)
// ---------------------------------------------------------------------------

class _CallOptionTile extends StatelessWidget {
  const _CallOptionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: color.withValues(alpha: 0.1),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        label,
        style: AppTextStyles.body(color: theme.colorScheme.onSurface),
      ),
      trailing: Icon(
        Icons.chevron_left,
        size: 18,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}
