import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../services/unlist_service.dart';
import '../../../../services/whatsapp_service.dart';
import '../../../../shared/widgets/emira_button.dart';
import '../../../../shared/widgets/emira_radio_button.dart';
import '../../../../shared/widgets/thin_material_card.dart';
import '../models/search_type.dart';
import '../providers/search_providers.dart';
import '../widgets/contact_detail_sheet.dart';
import '../widgets/contact_result_tile.dart';
import '../widgets/country_picker_sheet.dart';
import '../widgets/search_text_field_section.dart';
import '../widgets/shimmer_list_loader.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  bool _isDeleting = false;

  SearchType _searchType = SearchType.number;
  bool get _isNumberSearch => _searchType == SearchType.number;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _focusNode.requestFocus();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _selectSearchType(SearchType type) {
    setState(() {
      _searchType = type;
      _searchController.clear();
    });
    ref.read(searchQueryProvider.notifier).set('');
    ref.read(searchResultsProvider.notifier).update([]);
    _focusNode.unfocus();
    Future<void>.delayed(const Duration(milliseconds: 50), () {
      if (mounted) _focusNode.requestFocus();
    });
  }

  void _onSearchTextChanged(String value) {
    ref.read(searchQueryProvider.notifier).set(value);
    setState(() {});
  }

  Future<void> _onSearchPressed() async {
    _focusNode.unfocus();
    await performSearch(ref);

    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final searches = prefs.getStringList('recent_searches') ?? [];
      searches.remove(query);
      searches.insert(0, query);
      if (searches.length > 15) {
        searches.removeLast();
      }
      await prefs.setStringList('recent_searches', searches);
    }
  }

  void _showContactDetail(contact) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ContactDetailSheet(contact: contact),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLoading = ref.watch(isSearchLoadingProvider);
    final results = ref.watch(searchResultsProvider);
    final selectedCountry = ref.watch(selectedCountryProvider);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        appBar: AppBar(
          backgroundColor: theme.colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          title: Text(
            'بحث',
            style: AppTextStyles.title2(color: theme.colorScheme.onSurface),
          ),
        ),
        body: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    SearchTextFieldSection(
                      searchType: _searchType,
                      controller: _searchController,
                      focusNode: _focusNode,
                      selectedCountry: selectedCountry.displayName,
                      onCountryTap: _showCountryPicker,
                      onChanged: _onSearchTextChanged,
                      onClear: () {
                        _searchController.clear();
                        _onSearchTextChanged('');
                        ref.read(searchResultsProvider.notifier).update([]);
                      },
                    ),
                    const SizedBox(height: 10),
                    ThinMaterialCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Container(
                            height: 46,
                            decoration: BoxDecoration(
                              color: theme.brightness == Brightness.dark ? const Color(0xFF0F0F0F) : AppColors.systemGray6,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: theme.brightness == Brightness.dark 
                                    ? AppColors.neonPink.withValues(alpha: 0.2) 
                                    : AppColors.lightCardBorder,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _selectSearchType(SearchType.number),
                                    behavior: HitTestBehavior.opaque,
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: _isNumberSearch 
                                          ? (theme.brightness == Brightness.dark ? AppColors.darkSurfaceContainer : Colors.white)
                                          : Colors.transparent,
                                        borderRadius: BorderRadius.circular(10),
                                        border: _isNumberSearch && theme.brightness == Brightness.dark
                                            ? Border.all(color: AppColors.neonCyan.withValues(alpha: 0.5))
                                            : null,
                                        boxShadow: _isNumberSearch && theme.brightness != Brightness.dark
                                            ? [const BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))]
                                            : null,
                                      ),
                                      margin: const EdgeInsets.all(3),
                                      child: Text(
                                        'البحث بالرقم',
                                        style: AppTextStyles.subheadline(
                                          color: _isNumberSearch 
                                              ? (theme.brightness == Brightness.dark ? AppColors.neonCyan : theme.colorScheme.onSurface)
                                              : theme.colorScheme.onSurfaceVariant,
                                        ).copyWith(
                                          fontFamily: 'Tajawal', 
                                          fontWeight: _isNumberSearch ? FontWeight.bold : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _selectSearchType(SearchType.name),
                                    behavior: HitTestBehavior.opaque,
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: !_isNumberSearch 
                                          ? (theme.brightness == Brightness.dark ? AppColors.darkSurfaceContainer : Colors.white)
                                          : Colors.transparent,
                                        borderRadius: BorderRadius.circular(10),
                                        border: !_isNumberSearch && theme.brightness == Brightness.dark
                                            ? Border.all(color: AppColors.neonPink.withValues(alpha: 0.5))
                                            : null,
                                        boxShadow: !_isNumberSearch && theme.brightness != Brightness.dark
                                            ? [const BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))]
                                            : null,
                                      ),
                                      margin: const EdgeInsets.all(3),
                                      child: Text(
                                        'البحث بالاسم',
                                        style: AppTextStyles.subheadline(
                                          color: !_isNumberSearch 
                                              ? (theme.brightness == Brightness.dark ? AppColors.neonPink : theme.colorScheme.onSurface)
                                              : theme.colorScheme.onSurfaceVariant,
                                        ).copyWith(
                                          fontFamily: 'Tajawal', 
                                          fontWeight: !_isNumberSearch ? FontWeight.bold : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 2.8,
                            padding: EdgeInsets.zero,
                            children: [
                              _buildActionButton(
                                context: context,
                                title: 'بحث',
                                icon: Icons.person_search,
                                glowColor: AppColors.neonCyan,
                                onPressed: _onSearchPressed,
                              ),
                              _buildActionButton(
                                context: context,
                                title: 'واتساب',
                                icon: Icons.chat_bubble_outline,
                                glowColor: const Color(0xFF25D366),
                                onPressed: () {
                                  final number = results.isNotEmpty
                                      ? results.first.phoneNumber
                                      : _searchController.text;
                                  if (number.isNotEmpty) {
                                    WhatsAppService.open(
                                      phoneNumber: number,
                                      context: context,
                                    );
                                  }
                                },
                              ),
                              _buildActionButton(
                                context: context,
                                title: 'نسخ',
                                icon: Icons.copy,
                                glowColor: AppColors.neonPink,
                                onPressed: () {
                                  final value = _searchController.text.isNotEmpty
                                      ? _searchController.text
                                      : results.isNotEmpty
                                          ? results.first.phoneNumber
                                          : '';
                                  if (value.isNotEmpty) {
                                    Clipboard.setData(ClipboardData(text: value));
                                  }
                                },
                              ),
                              _buildActionButton(
                                context: context,
                                title: _isDeleting ? 'جاري...' : 'حذف',
                                icon: Icons.delete_outline,
                                glowColor: AppColors.danger,
                                isLoading: _isDeleting,
                                onPressed: _presentDeleteDialog,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ---- Results / Loading / Empty state ----
            if (isLoading)
              ShimmerListLoader()
            else if (results.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 48,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _searchController.text.isEmpty
                            ? 'ابحث بالاسم أو الرقم'
                            : 'لا توجد نتائج',
                        style: AppTextStyles.subheadline(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                        final contact = results[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ContactResultTile(
                            contact: contact,
                            onTap: () => _showContactDetail(contact),
                          ),
                        );
                      },
                      childCount: results.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCountryPicker() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const CountryPickerSheet(),
    );
  }

  Future<void> _presentDeleteDialog() async {
    if (_isDeleting) return;

    final results = ref.read(searchResultsProvider);
    if (results.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ابحث عن رقم لحذفه أولاً')),
        );
      }
      return;
    }

    final number = results.first.phoneNumber;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return AlertDialog(
          backgroundColor: theme.colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'حذف الرقم',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'هل أنت متأكد من حذف رقمك من دليل البحث العام؟\nلا يمكن التراجع عن هذا الإجراء.',
            textAlign: TextAlign.center,
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(
                      'إلغاء',
                      style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: AppColors.danger,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('حذف'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);

    try {
      final deleted = await UnlistService.unlistNumber(number);

      if (deleted) {
        ref.read(searchResultsProvider.notifier).update([]);
        _searchController.clear();
        ref.read(searchQueryProvider.notifier).set('');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم حذف رقمك من الدليل بنجاح'),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('لم يتم العثور على الرقم "$number" في الدليل'),
            ),
          );
        }
      }
    } catch (e) {
      // ignore: avoid_print
      print('[Unlist] Delete failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر حذف الرقم: ${e.toString().replaceFirst('Exception: ', '')}'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color glowColor,
    required VoidCallback onPressed,
    bool isLoading = false,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final backgroundColor = isDark ? const Color(0xFF161616) : AppColors.systemGray6;
    final borderColor = isDark ? glowColor.withValues(alpha: 0.5) : AppColors.lightCardBorder;
    final shadowColor = isDark ? glowColor.withValues(alpha: 0.15) : Colors.black12;
    final contentColor = isDark ? glowColor : theme.colorScheme.onSurface;

    return InkWell(
      onTap: isLoading ? null : onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 6,
              spreadRadius: 0,
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: contentColor,
                ),
              )
            else
              Icon(icon, size: 18, color: contentColor),
            const SizedBox(width: 8),
            Text(
              title,
              style: AppTextStyles.subheadline(
                color: contentColor,
              ).copyWith(
                fontFamily: 'Tajawal',
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
