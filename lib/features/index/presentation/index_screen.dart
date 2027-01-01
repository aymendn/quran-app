import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/common_widgets/custom_scaffold.dart';
import 'package:quran_app/features/home/presentation/home_controls.dart';
import 'package:quran_app/features/home/presentation/home_panel.dart';
import 'package:quran_app/features/index/presentation/chapters_view.dart';
import 'package:quran_app/features/index/presentation/juz_view.dart';
import 'package:quran_app/features/search/domain/quran_search.dart';
import 'package:quran_app/features/search/presentation/open_result.dart';
import 'package:quran_app/features/search/presentation/search_controller.dart';
import 'package:quran_app/features/search/presentation/search_field.dart';
import 'package:quran_app/features/search/presentation/search_results_view.dart';
import 'package:quran_app/features/search/presentation/search_start_view.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_pane.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/layout/pane_host.dart';

/// The surahs and the juz, with one search box for everything. In the sidebar,
/// the tafsir is one more tab.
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
    final tabs = _useTabs(context, ref);

    // Cleared by something else, to show what is behind the results
    ref.listen(searchQueryProvider, (_, query) {
      if (query.isNotEmpty || controller.text.trim().isEmpty) return;
      controller.clear();
      focusNode.unfocus();
    });
    ref.listen(homePanelProvider.select((home) => home.panel), (_, panel) {
      if (pane == null || panel == null) return;
      ref.read(searchQueryProvider.notifier).set('');
      focusNode.unfocus();
    });
    // The toolbar has a button to close it
    final hasCloseButton = pane != null &&
        !(pane.isDocked && HomeControls.of(context, ref) == HomeControls.toolbar);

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
        automaticallyImplyLeading: pane == null,
        leading: hasCloseButton ? CloseButton(onPressed: pane.close) : null,
        title: Padding(
          padding: EdgeInsetsDirectional.only(
            start: pane == null || hasCloseButton ? 0 : 16,
            end: 16,
          ),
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
              // A press here must not take the focus, which would remove it
              ? TextFieldTapRegion(child: SearchStartView(onSearch: search))
              : _IndexTabs(tabs),
    );
  }

  /// In the sidebar, the last tab and [homePanelProvider] follow each other.
  TabController _useTabs(BuildContext context, WidgetRef ref) {
    final pane = Pane.maybeOf(context);
    final isDocked = pane?.isDocked ?? false;
    HomePanel? panel() =>
        pane == null ? null : ref.read(homePanelProvider).panel;

    final ticker = useSingleTickerProvider();
    final tabs = useMemoized(
      () => TabController(
        length: pane == null ? 2 : 3,
        initialIndex: panel() == HomePanel.tafsir ? _tafsirTab : 0,
        vsync: ticker,
      ),
    );
    useEffect(() => tabs.dispose, [tabs]);
    final lastIndexTab = useRef(0);

    useEffect(() {
      void update() {
        final isTafsir = tabs.index == _tafsirTab;
        if (!isTafsir) lastIndexTab.value = tabs.index;
        final selected = isTafsir ? HomePanel.tafsir : HomePanel.contents;
        final shown = panel();
        if (shown == null || shown == selected) return;
        ref.read(homePanelProvider.notifier).open(selected, isDocked: isDocked);
      }

      tabs.addListener(update);
      return () => tabs.removeListener(update);
    }, [tabs, isDocked]);

    ref.listen(homePanelProvider.select((home) => home.panel), (_, shown) {
      if (pane == null || shown == null) return;
      final isTafsir = shown == HomePanel.tafsir;
      if (isTafsir == (tabs.index == _tafsirTab)) return;
      tabs.animateTo(isTafsir ? _tafsirTab : lastIndexTab.value);
    });
    return tabs;
  }
}

const _tafsirTab = 2;

class _IndexTabs extends StatelessWidget {
  const _IndexTabs(this.controller);

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    final hasTafsir = controller.length > _tafsirTab;
    return Column(
      children: [
        TabBar(
          controller: controller,
          tabs: [
            Tab(text: context.t.chapters),
            Tab(text: context.t.juzAndQuarters),
            if (hasTafsir) Tab(text: context.t.tafsir),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: controller,
            children: [
              const ChaptersView(),
              const JuzView(),
              if (hasTafsir) const TafsirPane(),
            ],
          ),
        ),
      ],
    );
  }
}
