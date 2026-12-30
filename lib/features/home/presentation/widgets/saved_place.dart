import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/data/quran_data.dart';
import 'package:quran_app/features/home/presentation/bookmark_controller.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/jump_controller.dart';
import 'package:quran_app/features/home/presentation/page_info_provider.dart';
import 'package:quran_app/features/search/data/quran_index_provider.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// Leads to the saved page from any other one. If the bookmark just moved here,
/// it takes it back instead.
class SavedPlace extends ConsumerWidget {
  const SavedPlace({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final bookmark = ref.watch(bookmarkControllerProvider);
    final movedFrom = ref.watch(movedBookmarkProvider);
    final isHere = bookmark == ref.watch(currentPageProvider);
    final index = ref.watch(quranIndexProvider).value;

    Widget? pill;
    if (movedFrom != null) {
      pill = _Pill(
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
      pill = _Pill(
        key: ValueKey(bookmark),
        icon: Symbols.bookmark_rounded,
        text: surah ?? page,
        detail: surah == null ? null : page,
        onTap: () => ref
            .read(jumpControllerProvider.notifier)
            .goTo(bookmark, label: surah ?? page),
      );
    }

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

class _Pill extends StatelessWidget {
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
