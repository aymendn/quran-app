import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/home_panel.dart';
import 'package:quran_app/features/home/presentation/page_info_provider.dart';
import 'package:quran_app/features/home/presentation/reader/reader_mode.dart';
import 'package:quran_app/features/home/presentation/widgets/page_facts.dart';
import 'package:quran_app/features/home/presentation/widgets/reading_bar.dart';
import 'package:quran_app/features/home/presentation/widgets/switch_theme_mode_button.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/layout/window_layout.dart';
import 'package:quran_app/router/routes.dart';

/// Where the reader is, and the small actions.
class TopMenuBar extends ConsumerWidget {
  const TopMenuBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(pageInfoProvider);
    final position = PageFacts(color: context.colors.onOverlay);
    final isSlim = WindowLayout.of(context).isShort;

    return ReadingBar.top(
      builder: (context, motion) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 9, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: BarEntrance(
                    motion: motion,
                    order: 0,
                    from: -10,
                    child: _SurahNames(info),
                  ),
                ),
                if (isSlim)
                  Expanded(
                    flex: 2,
                    child: BarEntrance(
                      motion: motion,
                      order: 1,
                      from: -10,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: position,
                      ),
                    ),
                  ),
                BarEntrance(
                  motion: motion,
                  order: 1,
                  from: -10,
                  child: const _Actions(),
                ),
              ],
            ),
            if (!isSlim)
              BarEntrance(
                motion: motion,
                order: 2,
                from: -10,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: 2, end: 11),
                  child: position,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SurahNames extends StatelessWidget {
  const _SurahNames(this.info);

  final PageInfo? info;

  @override
  Widget build(BuildContext context) {
    final info = this.info;
    if (info == null) return const SizedBox.shrink();

    final text = info.surahNames(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [...previous, ?current],
      ),
      child: Text(
        text,
        key: ValueKey(text),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: context.colors.onOverlay,
          fontSize: 20,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
      ),
    );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(readerModeProvider);
    final isLarge = mode == ReaderMode.scroll;
    // A phone on its side has no other choice
    final canChoose = mode == ReaderMode.spread ||
        isLarge && !WindowLayout.of(context).isShort;

    return IconButtonTheme(
      data: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: context.colors.onOverlay,
          iconSize: 22,
          padding: EdgeInsets.zero,
          fixedSize: const Size.square(44),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canChoose)
            IconButton(
              icon: Icon(
                isLarge
                    ? Symbols.auto_stories_rounded
                    : Symbols.zoom_in_rounded,
              ),
              tooltip: isLarge ? context.t.fitPages : context.t.fitWidth,
              onPressed: ref.read(pageFitProvider.notifier).toggle,
            ),
          IconButton(
            icon: const Icon(Symbols.search_rounded),
            tooltip: context.t.search,
            onPressed: () => openSearch(context, ref),
          ),
          const SwitchThemeModeButton(),
          IconButton(
            icon: const Icon(Symbols.settings_rounded),
            tooltip: context.t.settings,
            onPressed: () => context.goNamed(Routes.settings.name),
          ),
        ],
      ),
    );
  }
}
