import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/reader/reader_mode.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/memorize/data/mushaf_lines_provider.dart';
import 'package:quran_app/features/memorize/domain/page_lines.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';

/// What a tap shows.
enum MemorizeUnit {
  verse,
  line;

  List<PagePart> partsOf(PageLines page) => switch (this) {
        verse => page.verses,
        line => page.lines,
      };
}

class MemorizeState {
  const MemorizeState({
    required this.unit,
    this.lines,
    this.shown = const {},
    this.hasStarted = false,
  });

  final MemorizeUnit unit;

  /// Null while the pages are read as usual.
  final MushafLines? lines;

  /// For each page, the parts that are not hidden, in the order they were shown.
  final Map<int, List<int>> shown;

  /// Whether anything was shown since the start, so no more help is needed.
  final bool hasStarted;

  bool get isOn => lines != null;

  List<PagePart> partsOn(int page) {
    final lines = this.lines;
    if (lines == null || page > lines.pageCount) return const [];
    return unit.partsOf(lines.page(page));
  }

  List<int> shownOn(int page) => shown[page] ?? const [];

  bool isPageShown(int page) => shownOn(page).length == partsOn(page).length;
}

final memorizeProvider =
    NotifierProvider<MemorizeController, MemorizeState>(MemorizeController.new);

/// Hides the pages, and shows them again bit by bit to test the memory.
class MemorizeController extends Notifier<MemorizeState> {
  SharedPreferencesService get _prefs => ref.read(sharedPreferencesProvider);
  List<int> get _pages => ref.read(visiblePagesProvider);

  @override
  MemorizeState build() {
    // The lines are not the same in another riwayah
    ref.watch(activeRiwayahProvider);
    return MemorizeState(
      unit: MemorizeUnit.values.asNameMap()[_prefs.getMemorizeUnit()] ??
          MemorizeUnit.verse,
    );
  }

  Future<void> start() async {
    final lines = await ref.read(mushafLinesProvider.future);
    if (lines == null || !ref.mounted || state.isOn) return;
    ref.read(homeControllerProvider.notifier).closeMenu();
    state = MemorizeState(unit: state.unit, lines: lines);
  }

  void stop() => state = MemorizeState(unit: state.unit);

  void toggle() => state.isOn ? stop() : start();

  /// Hides everything again, as the parts are others.
  void setUnit(MemorizeUnit unit) {
    if (unit == state.unit) return;
    _prefs.setMemorizeUnit(unit.name);
    state = MemorizeState(
      unit: unit,
      lines: state.lines,
      hasStarted: state.hasStarted,
    );
  }

  /// Shows the first hidden part of the pages on the screen. Null if there is
  /// none.
  ({int page, PagePart part})? showNext() {
    for (final page in _pages) {
      final parts = state.partsOn(page);
      final shown = state.shownOn(page);
      for (var i = 0; i < parts.length; i++) {
        if (shown.contains(i)) continue;
        _set(page, [...shown, i]);
        return (page: page, part: parts[i]);
      }
    }
    return null;
  }

  /// Hides what was shown last.
  void hideLast() {
    for (final page in _pages.reversed) {
      final shown = state.shownOn(page);
      if (shown.isEmpty) continue;
      return _set(page, shown.sublist(0, shown.length - 1));
    }
  }

  /// Shows or hides one part, whatever is before it.
  void togglePart(int page, int index) {
    final shown = state.shownOn(page);
    _set(
      page,
      shown.contains(index)
          ? [...shown.where((i) => i != index)]
          : [...shown, index],
    );
  }

  /// Shows all of the pages on the screen, or hides them if they are.
  void toggleAll() {
    final isShown = _pages.every(state.isPageShown);
    for (final page in _pages) {
      final shown = state.shownOn(page);
      _set(page, [
        if (!isShown) ...[
          ...shown,
          for (var i = 0; i < state.partsOn(page).length; i++)
            if (!shown.contains(i)) i,
        ],
      ]);
    }
  }

  void _set(int page, List<int> shown) => state = MemorizeState(
        unit: state.unit,
        lines: state.lines,
        shown: {...state.shown, page: shown},
        hasStarted: true,
      );
}
