import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/data/quran_data.dart';
import 'package:quran_app/features/home/presentation/bookmark_controller.dart';
import 'package:quran_app/features/home/presentation/home_panel.dart';
import 'package:quran_app/features/home/presentation/reader/verse_at.dart';
import 'package:quran_app/features/memorize/data/mushaf_lines_provider.dart';
import 'package:quran_app/features/memorize/domain/page_lines.dart';
import 'package:quran_app/features/memorize/presentation/memorize_controller.dart';
import 'package:quran_app/features/search/data/quran_index_provider.dart';
import 'package:quran_app/features/search/domain/quran_index.dart';
import 'package:quran_app/features/search/presentation/open_result.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/layout/full_screen.dart';
import 'package:quran_app/layout/input.dart';
import 'package:share_plus/share_plus.dart';

enum _Action {
  tafsir,
  copy,
  share,
  bookmark,
  memorize,
  copyPage,
  fullScreen,
}

/// Opens a menu for the verse that is held, or clicked with the right button.
/// The right button also has what can be done with the page.
class PageMenu extends ConsumerStatefulWidget {
  const PageMenu({super.key, required this.page, required this.child});

  final int page;
  final Widget child;

  @override
  ConsumerState<PageMenu> createState() => _PageMenuState();
}

class _PageMenuState extends ConsumerState<PageMenu> {
  /// The verse of the menu. It stays while its color fades.
  PagePart? _marked;
  bool _isOpen = false;

  Future<VerseOnPage?> _verseAt(Offset position) async {
    final size = context.size;
    if (size == null) return null;
    final (lines, index) = await (
      ref.read(mushafLinesProvider.future),
      ref.read(quranIndexProvider.future),
    ).wait;
    if (lines == null || widget.page > lines.pageCount) return null;
    return verseAt(
      Offset(position.dx / size.width, position.dy / size.height),
      page: widget.page,
      lines: lines.page(widget.page),
      index: index,
    );
  }

  Future<void> _open(
    Offset local,
    Offset global, {
    required bool withPage,
  }) async {
    if (_isOpen) return;
    _isOpen = true;
    try {
      final found = await _verseAt(local);
      if (!mounted || found == null && !withPage) return;
      if (!withPage) HapticFeedback.selectionClick();
      setState(() => _marked = found?.part);

      final action = await _show(global, found?.verse, withPage: withPage);
      if (!mounted) return;
      if (action != null) await _run(action, found?.verse, global);
    } finally {
      _isOpen = false;
      if (mounted) setState(() {});
    }
  }

  Future<_Action?> _show(
    Offset position,
    IndexedVerse? verse, {
    required bool withPage,
  }) {
    final t = context.t;
    final colors = context.colors;
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final isMemorizing = ref.read(memorizeProvider).isOn;

    PopupMenuItem<_Action> item(_Action action, IconData icon, String label) =>
        PopupMenuItem(
          value: action,
          height: 44,
          child: Row(
            spacing: 14,
            children: [
              Icon(icon, size: 20, weight: 350, color: colors.textPrimary),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(color: colors.textPrimary, fontSize: 14),
                ),
              ),
            ],
          ),
        );

    return showMenu<_Action>(
      context: context,
      color: colors.menu,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.stroke),
      ),
      position: RelativeRect.fromRect(
        overlay.globalToLocal(position) & Size.zero,
        Offset.zero & overlay.size,
      ),
      items: [
        if (verse != null) ...[
          PopupMenuItem(
            enabled: false,
            height: 36,
            child: Text(
              verse.name(context),
              style: TextStyle(color: colors.textSecondary, fontSize: 13),
            ),
          ),
          item(_Action.tafsir, Symbols.menu_book_rounded, t.tafsir),
          item(_Action.copy, Symbols.content_copy_rounded, t.copyAyah),
          // Linux has nothing to share with
          if (defaultTargetPlatform != TargetPlatform.linux)
            item(_Action.share, Symbols.share_rounded, t.shareAyah),
        ],
        if (verse != null && withPage) const PopupMenuDivider(),
        if (withPage) ...[
          item(
            _Action.bookmark,
            Symbols.bookmark_rounded,
            ref.read(isBookmarkVisibleProvider)
                ? t.removeBookmark
                : t.bookmark,
          ),
          if (ref.read(hasMushafLinesProvider))
            item(
              _Action.memorize,
              Symbols.visibility_off_rounded,
              isMemorizing ? t.memorize.stop : t.memorize.title,
            ),
          item(_Action.copyPage, Symbols.tag_rounded, t.copyPageNumber),
          if (isDesktop)
            item(
              _Action.fullScreen,
              ref.read(fullScreenProvider)
                  ? Symbols.fullscreen_exit_rounded
                  : Symbols.fullscreen_rounded,
              ref.read(fullScreenProvider) ? t.exitFullScreen : t.fullScreen,
            ),
        ],
      ],
    );
  }

  Future<void> _run(_Action action, IndexedVerse? verse, Offset at) async {
    switch (action) {
      case _Action.tafsir:
        await _openTafsir(verse!);
      case _Action.copy:
        await _copy(_quote(verse!));
      case _Action.share:
        await SharePlus.instance.share(
          ShareParams(
            text: _quote(verse!),
            // Where the sheet points to on an iPad and a Mac
            sharePositionOrigin: at & const Size.square(1),
          ),
        );
      case _Action.bookmark:
        ref.read(bookmarkControllerProvider.notifier).toggle();
      case _Action.memorize:
        ref.read(memorizeProvider.notifier).toggle();
      case _Action.copyPage:
        await _copy('${widget.page}');
      case _Action.fullScreen:
        await ref.read(fullScreenProvider.notifier).toggle();
    }
  }

  Future<void> _openTafsir(IndexedVerse verse) async {
    final (index, hafs) = await (
      ref.read(quranIndexProvider.future),
      ref.read(hafsIndexProvider.future),
    ).wait;
    if (!mounted) return;
    openTafsirAt(context, ref, hafsIndexOf(verse, index: index, hafs: hafs));
  }

  /// The mushaf is in Arabic, so its reference is too.
  static String _quote(IndexedVerse verse) =>
      '﴿${verse.text}﴾ [${QuranData.chapters[verse.surah - 1].arabicName}: '
      '${verse.ayah}]';

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    context.showSnackBar(
      message: context.t.copied,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Holding shows or hides a verse then
    final isMemorizing =
        ref.watch(memorizeProvider.select((state) => state.isOn));

    return GestureDetector(
      onLongPressStart: isMemorizing
          ? null
          : (details) => _open(
                details.localPosition,
                details.globalPosition,
                withPage: false,
              ),
      onSecondaryTapUp: (details) => _open(
        details.localPosition,
        details.globalPosition,
        withPage: true,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (_marked case final part?)
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: _isOpen ? 1 : 0,
                duration: const Duration(milliseconds: 160),
                onEnd: () {
                  if (!_isOpen) setState(() => _marked = null);
                },
                child: CustomPaint(
                  painter: _MarkPainter(
                    part,
                    context.colors.accent.withValues(alpha: .18),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.part, this.color);

  final PagePart part;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Together, or lines would show where they meet
    final path = Path();
    for (final piece in part.pieces) {
      path.addPath(piece.outline(size), Offset.zero);
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.part != part || old.color != color;
}
