import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/data/quran_data.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/page_info_provider.dart';
import 'package:quran_app/features/home/presentation/widgets/reading_bar.dart';
import 'package:quran_app/features/home/presentation/widgets/switch_theme_mode_button.dart';
import 'package:quran_app/features/index/presentation/quarter_mark.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/router/routes.dart';

/// Where the reader is, and the small actions.
class TopMenuBar extends ConsumerWidget {
  const TopMenuBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(pageInfoProvider);
    final page = ref.watch(currentPageProvider);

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
                BarEntrance(
                  motion: motion,
                  order: 1,
                  from: -10,
                  child: const _Actions(),
                ),
              ],
            ),
            BarEntrance(
              motion: motion,
              order: 2,
              from: -10,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(top: 2, end: 11),
                child: _Position(page: page, info: info),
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

    String name(int surah) => QuranData.chapters[surah - 1].name(context);
    final first = name(info.first.surah);

    final text = info.hasManySurahs ? '$first – ${name(info.last.surah)}' : first;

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

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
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
          IconButton(
            icon: const Icon(Symbols.search_rounded),
            tooltip: context.t.search,
            onPressed: () => context.goNamed(Routes.search.name),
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

/// The ayahs, page, juz and hizb in one line.
class _Position extends StatelessWidget {
  const _Position({required this.page, required this.info});

  final int page;
  final PageInfo? info;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final info = this.info;

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        spacing: 16,
        children: [
          if (info != null)
            _Fact(
              t.verses,
              // With the surah, `112:1`, if there are several
              t.fromTo(
                from: info.hasManySurahs
                    ? '${info.first.surah}:${info.first.ayah}'
                    : info.first.ayah,
                to: info.hasManySurahs
                    ? '${info.last.surah}:${info.last.ayah}'
                    : info.last.ayah,
              ),
            ),
          _Fact(t.page, '$page'),
          if (info != null) ...[
            _Fact(t.juz, '${info.juz}'),
            _Fact(
              t.hizb,
              '${info.hizb}',
              trailing: QuarterPie(
                part: info.part,
                size: 11,
                fill: context.colors.onOverlay,
                outline: context.colors.onOverlay.withValues(alpha: .6),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value, {this.trailing});

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onOverlay;
    return Row(
      children: [
        Text.rich(
          TextSpan(
            text: '$label ',
            style: TextStyle(color: color.withValues(alpha: .6)),
            children: [
              TextSpan(
                text: value,
                style: TextStyle(color: color, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          style: const TextStyle(fontSize: 13, height: 1.5),
        ),
        if (trailing case final trailing?) ...[
          const SizedBox(width: 6),
          trailing,
        ],
      ],
    );
  }
}
