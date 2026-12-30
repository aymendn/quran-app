import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/data/quran_data.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_controller.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/utils/quran_utils.dart';

/// All the verses on the page of the one being read, in a slim bar. They share
/// the full width, or scroll if there are too many.
class TafsirPageStrip extends ConsumerWidget {
  const TafsirPageStrip({super.key});

  static const height = _barHeight + _above + _below;
  static const _barHeight = 32.0;
  static const _above = 2.0;
  static const _below = 10.0;
  static const _sides = 16.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tafsir = ref.watch(tafsirControllerProvider);
    final notifier = ref.read(tafsirControllerProvider.notifier);
    final verses = [
      for (final index in QuranUtils.versesInPage(tafsir.page))
        (index, QuranUtils.indexToChapterVerse(index + 1)),
    ];
    final hasManySurahs = verses.first.$2.$1 != verses.last.$2.$1;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        // Each page starts with its own scroll position
        key: ValueKey(tafsir.page),
        scrollDirection: Axis.horizontal,
        // Like the page, whatever the language of the app
        reverse: context.isLtr,
        padding: const EdgeInsets.symmetric(horizontal: _sides),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: constraints.maxWidth - _sides * 2,
          ),
          child: IntrinsicWidth(
            child: Stack(
              children: [
                Positioned.fill(
                  top: _above,
                  bottom: _below,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    for (final (i, (index, (surah, ayah)))
                        in verses.indexed) ...[
                      if (hasManySurahs && (i == 0 || ayah == 1))
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            10,
                            _above,
                            10,
                            _below,
                          ),
                          child: Text(
                            QuranData.chapters[surah - 1].name(context),
                            style: TextStyle(
                              fontSize: 12,
                              color: context.colors.label,
                            ),
                          ),
                        ),
                      Expanded(
                        child: _VerseButton(
                          ayah: ayah,
                          isSelected: index == tafsir.index,
                          onTap: () => notifier.goToVerse(index),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VerseButton extends HookWidget {
  const _VerseButton({
    required this.ayah,
    required this.isSelected,
    required this.onTap,
  });

  final int ayah;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isFirstBuild = useRef(true);

    useEffect(() {
      final isNew = isFirstBuild.value;
      isFirstBuild.value = false;
      if (!isSelected) return null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        Scrollable.of(context).position.ensureVisible(
              context.findRenderObject()!,
              alignment: .5,
              duration: Duration(milliseconds: isNew ? 0 : 250),
              curve: Curves.easeOut,
            );
      });
      return null;
    }, [isSelected]);

    final colors = context.colors;
    return Semantics(
      button: true,
      selected: isSelected,
      label: context.t.ayahNumber(n: ayah),
      excludeSemantics: true,
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          // The room around the bar can be tapped too
          child: Padding(
            padding: const EdgeInsets.only(
              top: TafsirPageStrip._above,
              bottom: TafsirPageStrip._below,
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              constraints: const BoxConstraints(minWidth: 40),
              height: TafsirPageStrip._barHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: isSelected ? 1 : 0),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$ayah',
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected ? colors.onPrimary : colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
