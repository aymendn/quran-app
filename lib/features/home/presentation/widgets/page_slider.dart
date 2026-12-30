import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/data/quran_data.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/jump_controller.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/search/data/quran_index_provider.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// Goes anywhere in the mushaf with one move. The page only changes once it is
/// let go, and the notice after a jump leads back.
class PageSlider extends ConsumerStatefulWidget {
  const PageSlider({super.key, required this.above});

  /// Makes room for the name of the place while the slider moves.
  final Widget above;

  @override
  ConsumerState<PageSlider> createState() => _PageSliderState();
}

class _PageSliderState extends ConsumerState<PageSlider> {
  /// Null unless it is being moved.
  double? _dragged;

  String _surahAt(int page) {
    final index = ref.read(quranIndexProvider).value;
    if (index == null || page > index.pageCount) return '';
    return QuranData.chapters[index.firstOnPage(page).surah - 1].name(context);
  }

  String _label(int page) {
    final surah = _surahAt(page);
    return surah.isEmpty ? '$page' : '$surah · $page';
  }

  void _onChanged(double value) {
    final before = _dragged == null ? null : _surahAt(_dragged!.round());
    if (before != null && before != _surahAt(value.round())) {
      HapticFeedback.selectionClick();
    }
    setState(() => _dragged = value);
  }

  void _onEnd(double value) {
    final page = value.round();
    setState(() => _dragged = null);
    if (page == ref.read(currentPageProvider)) return;
    final surah = _surahAt(page);
    ref.read(jumpControllerProvider.notifier).goTo(
          page,
          label: surah.isEmpty ? context.t.pageNumber(n: page) : surah,
        );
  }

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onOverlay;
    final current = ref.watch(currentPageProvider);
    final count = ref.watch(activeRiwayahProvider)?.pageCount ?? 604;
    // Loads the names
    ref.watch(quranIndexProvider);
    if (count < 2) return widget.above;
    final value = (_dragged ?? current.toDouble()).clamp(1.0, count.toDouble());

    final slider = SliderTheme(
      data: SliderThemeData(
        trackHeight: 2,
        activeTrackColor: color.withValues(alpha: .8),
        inactiveTrackColor: color.withValues(alpha: .25),
        thumbColor: color,
        thumbShape: const RoundSliderThumbShape(
          enabledThumbRadius: 7,
          elevation: 0,
          pressedElevation: 0,
        ),
        overlayColor: color.withValues(alpha: .12),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
        showValueIndicator: ShowValueIndicator.onDrag,
        valueIndicatorShape: const RoundedRectSliderValueIndicatorShape(),
        valueIndicatorColor: color,
        valueIndicatorTextStyle: TextStyle(
          color: context.colors.overlay.withValues(alpha: 1),
          fontFamily: context.textTheme.bodyMedium?.fontFamily,
          fontSize: 14,
        ),
      ),
      // The mushaf starts on the right, whatever the language
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Slider(
          min: 1,
          max: count.toDouble(),
          value: value,
          label: _label(value.round()),
          semanticFormatterCallback: (value) => _label(value.round()),
          onChanged: _onChanged,
          onChangeEnd: _onEnd,
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedOpacity(
          opacity: _dragged == null ? 1 : 0,
          duration: const Duration(milliseconds: 120),
          child: widget.above,
        ),
        slider,
      ],
    );
  }
}
