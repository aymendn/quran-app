import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/search/data/quran_index_provider.dart';
import 'package:quran_app/features/search/domain/quran_search.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';

final searchQueryProvider =
    NotifierProvider.autoDispose<SearchQuery, String>(SearchQuery.new);

class SearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String query) => state = query.trim();
}

final searchResultsProvider = Provider.autoDispose<AsyncValue<SearchResults>>(
  (ref) {
    final query = ref.watch(searchQueryProvider);
    final page = ref.watch(currentPageProvider);
    return ref.watch(quranSearchProvider).whenData(
          (search) => search.search(
            query,
            currentSurah: search.index.firstOnPage(page).surah,
          ),
        );
  },
);

final recentSearchesProvider =
    NotifierProvider<RecentSearches, List<String>>(RecentSearches.new);

class RecentSearches extends Notifier<List<String>> {
  static const _max = 6;

  @override
  List<String> build() => ref.read(sharedPreferencesProvider).getRecentSearches();

  void add(String query) {
    if (query.isEmpty) return;
    _save([query, ...state.where((e) => e != query)].take(_max).toList());
  }

  void clear() => _save([]);

  void _save(List<String> value) {
    state = value;
    ref.read(sharedPreferencesProvider).setRecentSearches(value);
  }
}
