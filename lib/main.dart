import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/localization/locale_provider.dart';
import 'l10n/app_localizations.dart';
import 'routes/app_router.dart';
import 'services/access_control_service.dart';
import 'features/access_control/presentation/pages/restricted_page.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabaseAnonKey,
  );

  final service = AccessControlService();
  final isActive = await service.isAccessActive();
  debugPrint('--- DEBUG: isActive final decision: $isActive ---');

  if (isActive) {
    final container = ProviderContainer();
    await container.read(themeModeProvider.notifier).init();
    await container.read(localeProvider.notifier).init();

    runApp(
      UncontrolledProviderScope(
        container: container,
        child: const TrueCallerApp(),
      ),
    );
  } else {
    runApp(const _DisabledApp());
  }
}

class TrueCallerApp extends ConsumerWidget {
  const TrueCallerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: 'منهو',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: AppRouter.router,
    );
  }
}

class _DisabledApp extends StatelessWidget {
  const _DisabledApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const RestrictedPage(),
    );
  }
}
