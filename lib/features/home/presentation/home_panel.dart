import 'package:bottom_sheet/bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/jump_controller.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_bottom_sheet.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_controller.dart';
import 'package:quran_app/layout/window_layout.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/router/routes.dart';

/// What can be open beside the page.
enum HomePanel { contents, tafsir }

typedef HomePanelState = ({
  HomePanel? panel,

  /// Goes up each time the search box should get the focus.
  int searches,
});

final homePanelProvider =
    NotifierProvider<HomePanelController, HomePanelState>(
  HomePanelController.new,
);

class HomePanelController extends Notifier<HomePanelState> {
  SharedPreferencesService get _prefs => ref.read(sharedPreferencesProvider);

  @override
  HomePanelState build() => (
        panel: HomePanel.values.asNameMap()[_prefs.getPanel()],
        searches: 0,
      );

  /// It opens again with the app if [isDocked].
  void open(HomePanel panel, {required bool isDocked}) {
    state = (panel: panel, searches: 0);
    _prefs.setPanel(isDocked ? panel.name : null);
  }

  void search({required bool isDocked}) {
    final searches = state.searches;
    open(HomePanel.contents, isDocked: isDocked);
    state = (panel: HomePanel.contents, searches: searches + 1);
  }

  void close() {
    if (state.panel == null) return;
    state = (panel: null, searches: 0);
    _prefs.setPanel(null);
    // It may have covered the notice
    ref.read(jumpControllerProvider.notifier).startTimer();
  }
}

/// Opens [panel] in the way that suits the window: a screen or a sheet on a
/// phone, beside the page otherwise. If it is there already, it closes.
void toggleHomePanel(BuildContext context, WidgetRef ref, HomePanel panel) {
  final layout = WindowLayout.of(context);
  if (layout.isCompact) {
    switch (panel) {
      case HomePanel.contents:
        context.goNamed(Routes.index_.name);
      case HomePanel.tafsir:
        _showTafsirSheet(context, ref);
    }
    return;
  }

  final controller = ref.read(homePanelProvider.notifier);
  if (ref.read(homePanelProvider).panel == panel) {
    controller.close();
  } else {
    controller.open(panel, isDocked: layout.canDock);
  }
}

/// Shows the tafsir of the verse at [index], even if it is open already.
void openTafsirAt(BuildContext context, WidgetRef ref, int index) {
  final isOpen = ref.read(homePanelProvider).panel == HomePanel.tafsir;
  if (isOpen && !WindowLayout.of(context).isCompact) {
    ref.read(tafsirControllerProvider.notifier).goToVerse(index);
    return;
  }
  ref.read(tafsirStartProvider).index = index;
  toggleHomePanel(context, ref, HomePanel.tafsir);
}

void openSearch(BuildContext context, WidgetRef ref) {
  final layout = WindowLayout.of(context);
  if (layout.isCompact) {
    context.goNamed(Routes.search.name);
  } else {
    ref.read(homePanelProvider.notifier).search(isDocked: layout.canDock);
  }
}

Future<void> _showTafsirSheet(BuildContext context, WidgetRef ref) async {
  await showFlexibleBottomSheet(
    minHeight: 0.2,
    initHeight: 0.8,
    maxHeight: 1,
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    bottomSheetBorderRadius: const BorderRadius.vertical(
      top: Radius.circular(8),
    ),
    bottomSheetColor: context.theme.scaffoldBackgroundColor,
    builder: (context, scrollController, bottomSheetOffset) {
      return TafsirBottomSheet(
        scrollController: scrollController,
        bottomSheetOffset: bottomSheetOffset,
      );
    },
    anchors: [0, 0.8, 1],
    isSafeArea: true,
  );
  // The sheet covered the notice
  if (context.mounted) {
    ref.read(jumpControllerProvider.notifier).startTimer();
  }
}
