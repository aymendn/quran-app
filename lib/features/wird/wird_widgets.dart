import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/common_widgets/options_sheet.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/wird/wird_controller.dart';
import 'package:quran_app/i18n/strings.g.dart';

Future<void> showWirdSheet(BuildContext context) =>
    showOptionsSheet(context, const _WirdSheet());

class _WirdSheet extends ConsumerWidget {
  const _WirdSheet();

  static const _choices = [null, 7, 10, 15, 30, 60];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.wird;
    final wird = ref.watch(wirdProvider);
    return OptionsSheet<int?>(
      title: t.title,
      selected: wird.days,
      onSelected: ref.read(wirdProvider.notifier).setDays,
      options: [
        for (final days in _choices)
          SheetOption(
            value: days,
            title: days == null ? t.off : t.finishIn(n: days),
            subtitle: days == null
                ? null
                : t.pagesADay(n: WirdState.pagesADay(wird.pageCount, days)),
          ),
      ],
    );
  }
}

/// In the settings.
class WirdTile extends ConsumerWidget {
  const WirdTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.wird;
    final wird = ref.watch(wirdProvider);
    return ListTile(
      leading: const Icon(Symbols.event_repeat),
      onTap: () => showWirdSheet(context),
      title: Text(t.title),
      trailing: Text(wird.days == null ? t.off : t.pagesADay(n: wird.goal)),
    );
  }
}

String _progressText(BuildContext context, WirdState wird) => wird.isDone
    ? context.t.wird.done
    : context.t.wird.progress(n: wird.read.length, goal: wird.goal);

/// How far today's pages are, in a thin line for the dark bars. Nothing without
/// a goal.
class WirdLine extends ConsumerWidget {
  const WirdLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wird = ref.watch(wirdProvider);
    if (wird.days == null) return const SizedBox.shrink();
    final color = context.colors.onOverlay;

    return InkWell(
      onTap: () => showWirdSheet(context),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            _Ring(progress: wird.progress, color: color),
            Flexible(
              child: Text(
                _progressText(context, wird),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color.withValues(alpha: .8),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The same as a [WirdLine], for the toolbar.
class WirdButton extends ConsumerWidget {
  const WirdButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wird = ref.watch(wirdProvider);
    if (wird.days == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: _progressText(context, wird),
      onPressed: () => showWirdSheet(context),
      icon: _Ring(progress: wird.progress, color: context.colors.textPrimary),
    );
  }
}

/// Fills during the day, and is a check mark at the end.
class _Ring extends StatelessWidget {
  const _Ring({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (progress >= 1) {
      return Icon(Symbols.check_circle_rounded, fill: 1, size: 18, color: color);
    }
    return SizedBox.square(
      dimension: 18,
      child: Padding(
        padding: const EdgeInsets.all(1.5),
        child: ExcludeSemantics(
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 2.5,
            color: color,
            backgroundColor: color.withValues(alpha: .2),
          ),
        ),
      ),
    );
  }
}
