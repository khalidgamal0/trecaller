import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/domain/entities/contact.dart';
import '../../../../shared/widgets/recent_search_list_view.dart';
import '../../../profile/presentation/pages/profile_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Contact> _recentSearch = [];

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
  }

  Future<void> _loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    final queries = prefs.getStringList('recent_searches') ?? [];
    setState(() {
      _recentSearch = queries
          .map((q) => Contact(id: q, name: q, phoneNumber: q))
          .toList();
    });
  }

  Future<void> _persistRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    final queries = _recentSearch.map((c) => c.id).toList();
    await prefs.setStringList('recent_searches', queries);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkScaffold : AppColors.offWhite,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _HeaderEcosystem(
                      onSearchTap: () => context.push('/search'),
                    ),
                  ),
                  if (_recentSearch.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyState(),
                    )
                  else
                    SliverToBoxAdapter(
                      child: RecentSearchListView(
                        recentSearch: _recentSearch,
                        onClear: () async {
                          setState(() => _recentSearch = []);
                          await _persistRecentSearches();
                        },
                        onContactTap: (contact) =>
                            context.push('/contact-detail', extra: contact),
                        onRemoveItem: (contact) async {
                          setState(() {
                            _recentSearch.removeWhere(
                              (c) => c.id == contact.id,
                            );
                          });
                          await _persistRecentSearches();
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderEcosystem extends StatelessWidget {
  const _HeaderEcosystem({required this.onSearchTap});

  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = Supabase.instance.client.auth.currentUser;
    final userName =
        user?.userMetadata?['full_name'] as String? ?? l10n.userLabel;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final children = <Widget>[
              Row(
                children: [
                  Image.asset(
                    isDark ? AppAssets.darkLogo : AppAssets.homeBranding,
                    height: 32,
                    fit: BoxFit.contain,
                  ),
                  const Spacer(),
                  _ThemeToggleButton(),
                  const SizedBox(width: 8),
                  Material(
                    color: Colors.white.withValues(alpha: 0.1),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const ProfileScreen(),
                          ),
                        );
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          Icons.person,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.welcomeBack,
                  style: AppTextStyles.footnote(
                    color: Colors.white.withValues(alpha: 0.7),
                    weight: FontWeight.w700,
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  userName,
                  style: AppTextStyles.subheadline(
                    color: Colors.white,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final bannerHeight = (constraints.maxWidth * 0.35).clamp(
                    120.0,
                    160.0,
                  );

                  return Container(
                    height: bannerHeight,
                    width: double.infinity,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: isDark
                          ? const LinearGradient(
                              colors: [AppColors.neonPink, AppColors.neonCyan],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: isDark
                            ? Image.asset(
                                AppAssets.darkLogo,
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.contain,
                                alignment: Alignment.center,
                                errorBuilder: (_, __, ___) => Container(
                                  color: Colors.black,
                                  child: const Center(
                                    child: Icon(Icons.image,
                                        color: Colors.white54),
                                  ),
                                ),
                              )
                            : ColorFiltered(
                                colorFilter: ColorFilter.mode(
                                  Colors.white,
                                  BlendMode.srcIn,
                                ),
                                child: Image.asset(
                                  AppAssets.homeBranding,
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.contain,
                                  alignment: Alignment.center,
                                  errorBuilder: (_, __, ___) => Container(
                                    color:
                                        Colors.white.withValues(alpha: 0.1),
                                    child: const Center(
                                      child: Icon(Icons.image,
                                          color: Colors.white54),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: isDark
                      ? [
                          BoxShadow(
                            color: AppColors.neonCyan.withValues(alpha: 0.25),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ]
                      : [],
                ),
                child: Material(
                  color: isDark
                      ? const Color(0xFF1A1F2C)
                      : Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(28),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: onSearchTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search,
                            size: 18,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.searchByNumberOrName,
                            style: AppTextStyles.footnote(
                              color: Colors.white.withValues(alpha: 0.6),
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 12,
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
    ];

    if (isDark) {
      return Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          gradient: LinearGradient(
            colors: [AppColors.neonPink, AppColors.neonCyan],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(29),
          ),
          child: ColoredBox(
            color: Colors.black,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
              child: Column(
                children: children,
              ),
            ),
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: ColoredBox(
        color: AppColors.deepNavy,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: Column(
            children: children,
          ),
        ),
      ),
    );
  }
}

class _ThemeToggleButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark =
        themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);

    return Material(
      color: Colors.white.withValues(alpha: 0.1),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => ref.read(themeModeProvider.notifier).toggleLightDark(),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            isDark ? Icons.light_mode : Icons.dark_mode,
            size: 18,
            color: isDark ? AppColors.neonCyan : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.phone,
            size: 60,
            color: Colors.grey.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.recentSearches,
            style: AppTextStyles.title2(color: onSurface),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              l10n.searchByNumberOrName,
              style: AppTextStyles.body(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
