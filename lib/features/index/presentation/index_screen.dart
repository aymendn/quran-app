import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/common_widgets/custom_scaffold.dart';
import 'package:quran_app/features/index/presentation/chapters_view.dart';
import 'package:quran_app/features/index/presentation/juz_view.dart';
import 'package:quran_app/features/search/domain/quran_search.dart';
import 'package:quran_app/features/search/presentation/open_result.dart';
import 'package:quran_app/features/search/presentation/search_controller.dart';
import 'package:quran_app/features/search/presentation/search_field.dart';
import 'package:quran_app/features/search/presentation/search_results_view.dart';
import 'package:quran_app/features/search/presentation/search_start_view.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/layout/pane_host.dart';

/// The surahs and the juz, with one search box for everything.
class IndexScreen extends HookConsumerWidget {
  const IndexScreen({super.key, this.autofocus = false, this.searches = 0});

  /// Opens the keyboard at once.
  final bool autofocus;

  /// Puts the focus in the search box each time it goes up.
  final int searches;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = useTextEditingController();
    final focusNode = useFocusNode();
    final isFocused = useListenableSelector(focusNode, () => focusNode.hasFocus);
    final hasQuery = ref.watch(searchQueryProvider).isNotEmpty;

    useEffect(() {
      if (searches > 0) focusNode.requestFocus();
      return null;
    }, [searches]);
    final pane = Pane.maybeOf(context);

    void search(String query) {
      controller.value = TextEditingValue(
        text: query,
        selection: TextSelection.collapsed(offset: query.length),
      );
      ref.read(searchQueryProvider.notifier).set(query);
    }

    void openFirst() {
      final results = ref.read(searchResultsProvider).value;
      if (results == null) return;
      if (results.places.firstOrNull case final place?) {
        openPlace(context, ref, place);
      } else if (results.surahs.firstOrNull case final chapter?) {
        openChapter(context, ref, chapter);
      } else if (results.verses.firstOrNull case final VerseMatch match?) {
        openVerse(context, ref, match.verse);
      }
    }

    return CustomScaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        scrolledUnderElevation: 0,
        leading: pane == null ? null : CloseButton(onPressed: pane.close),
        title: Padding(
          padding: const EdgeInsetsDirectional.only(end: 16),
          child: SearchField(
            controller: controller,
            focusNode: focusNode,
            autofocus: autofocus,
            onChanged: ref.read(searchQueryProvider.notifier).set,
            onSubmitted: openFirst,
            onClear: () => search(''),
          ),
        ),
      ),
      body: hasQuery
          ? const SearchResultsView()
          : isFocused
              ? SearchStartView(onSearch: search)
              : const _IndexTabs(),
    );
  }
}

class _IndexTabs extends StatelessWidget {
  const _IndexTabs();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: context.t.chapters),
              Tab(text: context.t.juzAndQuarters),
            ],
          ),
          const Expanded(
            child: TabBarView(children: [ChaptersView(), JuzView()]),
          ),
        ],
      ),
    );
  }
}
