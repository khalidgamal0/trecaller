import 'package:go_router/go_router.dart';

import '../features/auth/presentation/pages/auth_page.dart';
import '../features/call_detail/presentation/pages/call_detail_page.dart';
import '../features/contact_consent/presentation/pages/contact_consent_page.dart';
import '../features/contact_detail/presentation/pages/contact_detail_page.dart';
import '../shared/domain/entities/contact.dart';
import '../features/contacts/presentation/pages/contacts_page.dart';
import '../features/country_picker/presentation/pages/country_picker_page.dart';
import '../features/recent_calls/presentation/pages/recent_calls_page.dart';
import '../features/search/presentation/pages/search_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';
import '../features/shell/presentation/pages/main_shell_page.dart';
import '../features/splash/presentation/pages/splash_page.dart';
import '../features/unknown_contact/presentation/pages/unknown_contact_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/auth',
        name: 'auth',
        builder: (context, state) => const AuthPage(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const MainShellPage(),
      ),
      GoRoute(
        path: '/search',
        name: 'search',
        builder: (context, state) => const SearchPage(),
      ),
      GoRoute(
        path: '/contacts',
        name: 'contacts',
        builder: (context, state) => const ContactsPage(),
      ),
      GoRoute(
        path: '/contact-detail',
        name: 'contact-detail',
        builder: (context, state) => ContactDetailPage(
          contact: state.extra as Contact,
        ),
      ),
      GoRoute(
        path: '/call-detail',
        name: 'call-detail',
        builder: (context, state) => const CallDetailPage(),
      ),
      GoRoute(
        path: '/recent-calls',
        name: 'recent-calls',
        builder: (context, state) => const RecentCallsPage(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/unknown-contact',
        name: 'unknown-contact',
        builder: (context, state) => const UnknownContactPage(),
      ),
      GoRoute(
        path: '/contact-consent',
        name: 'contact-consent',
        builder: (context, state) => const ContactConsentPage(),
      ),
      GoRoute(
        path: '/country-picker',
        name: 'country-picker',
        builder: (context, state) => const CountryPickerPage(),
      ),
    ],
  );
}
