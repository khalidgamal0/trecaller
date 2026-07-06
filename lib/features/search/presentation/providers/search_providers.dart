import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/search_service.dart';
import '../../../../shared/data/dummy_data.dart';
import '../../../../shared/domain/entities/contact.dart';
import '../../../../shared/domain/entities/country.dart';

// ---------------------------------------------------------------------------
// Service
// ---------------------------------------------------------------------------

final searchServiceProvider = Provider<SearchService>(
  (ref) => SearchService(),
);

// ---------------------------------------------------------------------------
// Search query text
// ---------------------------------------------------------------------------

final searchQueryProvider =
    NotifierProvider<_StringNotifier, String>(_StringNotifier.new);

class _StringNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

// ---------------------------------------------------------------------------
// Selected country
// ---------------------------------------------------------------------------

final selectedCountryProvider =
    NotifierProvider<_CountryNotifier, Country>(_CountryNotifier.new);

class _CountryNotifier extends Notifier<Country> {
  @override
  Country build() => DummyData.defaultCountry;

  void set(Country country) => state = country;
}

// ---------------------------------------------------------------------------
// Loading flag
// ---------------------------------------------------------------------------

final isSearchLoadingProvider =
    NotifierProvider<_BoolNotifier, bool>(_BoolNotifier.new);

class _BoolNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  // ignore: use_setters_to_change_properties
  void update(bool value) => state = value;
}

// ---------------------------------------------------------------------------
// Results list
// ---------------------------------------------------------------------------

final searchResultsProvider =
    NotifierProvider<_ContactListNotifier, List<Contact>>(
        _ContactListNotifier.new);

class _ContactListNotifier extends Notifier<List<Contact>> {
  @override
  List<Contact> build() => [];

  // ignore: use_setters_to_change_properties
  void update(List<Contact> value) => state = value;
}

// ---------------------------------------------------------------------------
// Search action
// ---------------------------------------------------------------------------

/// Call this from the Search button press.
/// Updates [isSearchLoadingProvider] and [searchResultsProvider].
Future<void> performSearch(WidgetRef ref) async {
  final query = ref.read(searchQueryProvider);
  if (query.trim().isEmpty) {
    ref.read(searchResultsProvider.notifier).update([]);
    return;
  }

  ref.read(isSearchLoadingProvider.notifier).update(true);
  ref.read(searchResultsProvider.notifier).update([]);

  try {
    final country = ref.read(selectedCountryProvider);
    final service = ref.read(searchServiceProvider);

    final results = await service.searchContactsAdvanced(
      query: query,
      countryId: country.id,
    );

    ref.read(searchResultsProvider.notifier).update(results);
  } catch (e) {
    // ignore: avoid_print
    print('❌ [Search] Failed: $e');
    ref.read(searchResultsProvider.notifier).update([]);
  } finally {
    ref.read(isSearchLoadingProvider.notifier).update(false);
  }
}
