import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/data/quran_data.dart';
import 'package:quran_app/features/home/presentation/bookmark_controller.dart';
import 'package:quran_app/features/home/presentation/jump_controller.dart';
import 'package:quran_app/features/home/presentation/page_info_provider.dart';
import 'package:quran_app/features/search/data/quran_index_provider.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// Leads to the saved page from any other one. If the bookmark just moved here,
/// it takes it back instead.
class SavedPlace extends ConsumerWidget {
  const SavedPlace({super.key}) : _isCompact = false;

  /// A small button for a toolbar.
  const SavedPlace.compact({super.key}) : _isCompact = true;

  final bool _isCompact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final bookmark = ref.watch(bookmarkControllerProvider);
    final movedFrom = ref.watch(movedBookmarkProvider);
    final isHere = ref.watch(isBookmarkVisibleProvider);
    final index = ref.watch(quranIndexProvider).value;

    final pillOf = _isCompact ? _ToolbarPill.new : _BarPill.new;
    Widget? pill;
    if (movedFrom != null) {
      pill = pillOf(
        key: const ValueKey('moved'),
        text: t.bookmarkMoved(n: movedFrom),
        action: t.undo,
        onTap: ref.read(bookmarkControllerProvider.notifier).toggle,
      );
    } else if (bookmark != null && !isHere) {
      final info = index == null ? null : PageInfo.of(index, bookmark);
      final page = t.pageNumber(n: bookmark);
      final surah = info == null
          ? null
          : QuranData.chapters[info.first.surah - 1].name(context);
      pill = pillOf(
        key: ValueKey(bookmark),
        icon: Symbols.bookmark_rounded,
        text: surah ?? page,
        detail: surah == null ? null : page,
        onTap: () => ref
            .read(jumpControllerProvider.notifier)
            .goTo(bookmark, label: surah ?? page),
      );
    }

    if (_isCompact) return pill ?? const SizedBox.shrink();

    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 240);
    return AnimatedSize(
      duration: duration,
      curve: Curves.easeOutCubic,
      alignment: Alignment.bottomCenter,
      child: AnimatedSwitcher(
        duration: duration,
        child: pill ?? const SizedBox(width: double.infinity),
      ),
    );
  }
}

abstract class _Pill extends StatelessWidget {
  const _Pill({
    super.key,
    required this.text,
    required this.onTap,
    this.icon,
    this.detail,
    this.action,
  });

  final IconData? icon;
  final String text;
  final String? detail;

  /// An arrow if null.
  final String? action;
  final VoidCallback onTap;
}

class _ToolbarPill extends _Pill {
  const _ToolbarPill({
    super.key,
    required super.text,
    required super.onTap,
    super.icon,
    super.detail,
    super.action,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const style = TextStyle(fontSize: 13, height: 1.4);
    return Tooltip(
      message: detail ?? '',
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: colors.textSecondary,
          minimumSize: const Size(0, 34),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (icon != null) Icon(icon, fill: 1, size: 16),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
            if (action case final action?)
              Text(
                action,
                style: style.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              )
            else
              // Flips by itself in Arabic
              const Icon(Icons.arrow_forward_rounded, size: 15),
          ],
        ),
      ),
    );
  }
}

class _BarPill extends _Pill {
  const _BarPill({
    super.key,
    required super.text,
    required super.onTap,
    super.icon,
    super.detail,
    super.action,
  });

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onOverlay;
    final style = TextStyle(color: color, fontSize: 14, height: 1.4);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Center(
        heightFactor: 1,
        child: Material(
          color: color.withValues(alpha: .12),
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, fill: 1, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                  if (detail case final detail?) ...[
                    const SizedBox(width: 8),
                    Text(
                      detail,
                      style: style.copyWith(color: color.withValues(alpha: .6)),
                    ),
                  ],
                  const SizedBox(width: 12),
                  if (action case final action?)
                    Text(
                      action,
                      style: style.copyWith(fontWeight: FontWeight.w600),
                    )
                  else
                    // Flips by itself in Arabic
                    const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
