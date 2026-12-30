import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_app/features/home/presentation/bookmark_controller.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/home_panel.dart';
import 'package:quran_app/features/home/presentation/reader/mushaf_reader.dart';
import 'package:quran_app/features/home/presentation/widgets/shortcuts_dialog.dart';
import 'package:quran_app/features/memorize/data/mushaf_lines_provider.dart';
import 'package:quran_app/features/memorize/presentation/memorize_controller.dart';
import 'package:quran_app/layout/full_screen.dart';
import 'package:quran_app/router/routes.dart';

/// The keyboard on the reading screen. The left arrow is always the next page.
///
/// It has its own focus scope, which takes the keys whenever nothing inside has
/// the focus.
class HomeShortcuts extends ConsumerStatefulWidget {
  const HomeShortcuts({super.key, required this.reader, required this.child});

  final GlobalKey<MushafReaderState> reader;
  final Widget child;

  @override
  ConsumerState<HomeShortcuts> createState() => _HomeShortcutsState();
}

class _HomeShortcutsState extends ConsumerState<HomeShortcuts> {
  final _scope = FocusScopeNode(debugLabel: 'reading screen');

  @override
  void dispose() {
    _scope.dispose();
    super.dispose();
  }

  bool get _isTyping =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorStateOfType<EditableTextState>() !=
      null;

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    final key = event.logicalKey;

    final isMac = defaultTargetPlatform == TargetPlatform.macOS;
    // On a Mac, this is the job of the menu bar
    if (isMac && keyboard.isMetaPressed && keyboard.isControlPressed) {
      return KeyEventResult.ignored;
    }
    if (!isMac && key == LogicalKeyboardKey.f11) {
      if (event is KeyDownEvent) ref.read(fullScreenProvider.notifier).toggle();
      return KeyEventResult.handled;
    }
    final isCommand =
        isMac ? keyboard.isMetaPressed : keyboard.isControlPressed;
    if (isCommand) {
      if (event is KeyRepeatEvent) return KeyEventResult.ignored;
      return _onCommand(key);
    }
    if (keyboard.isAltPressed ||
        keyboard.isMetaPressed ||
        keyboard.isControlPressed) {
      return KeyEventResult.ignored;
    }

    if (key == LogicalKeyboardKey.escape) return _onEscape();
    if (_isTyping) return KeyEventResult.ignored;
    if (event.character case '?' || '؟') {
      if (event is KeyDownEvent) showShortcuts(context);
      return KeyEventResult.handled;
    }

    final reader = widget.reader.currentState;
    if (key == LogicalKeyboardKey.arrowLeft) {
      reader?.turn(1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      reader?.turn(-1);
    } else if (key == LogicalKeyboardKey.pageDown) {
      reader?.advance(1);
    } else if (key == LogicalKeyboardKey.pageUp) {
      reader?.advance(-1);
    } else if (!_scope.hasPrimaryFocus) {
      // These also press buttons and move through lists
      return KeyEventResult.ignored;
    } else if (ref.read(memorizeProvider).isOn &&
        (key == LogicalKeyboardKey.space ||
            key == LogicalKeyboardKey.arrowDown ||
            key == LogicalKeyboardKey.arrowUp)) {
      final isBack =
          key == LogicalKeyboardKey.arrowUp || keyboard.isShiftPressed;
      if (isBack) {
        ref.read(memorizeProvider.notifier).hideLast();
      } else if (event is KeyDownEvent) {
        // Holding the key would give everything away
        reader?.recite();
      }
    } else if (key == LogicalKeyboardKey.space) {
      reader?.advance(keyboard.isShiftPressed ? -1 : 1);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      reader?.advance(1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      reader?.advance(-1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// They are named in the tooltips of the toolbar.
  KeyEventResult _onCommand(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.keyF) {
      openSearch(context, ref);
    } else if (key == LogicalKeyboardKey.keyI) {
      toggleHomePanel(context, ref, HomePanel.contents);
    } else if (key == LogicalKeyboardKey.keyT) {
      toggleHomePanel(context, ref, HomePanel.tafsir);
    } else if (key == LogicalKeyboardKey.keyD) {
      ref.read(bookmarkControllerProvider.notifier).toggle();
    } else if (key == LogicalKeyboardKey.keyR) {
      if (!ref.read(hasMushafLinesProvider)) return KeyEventResult.ignored;
      ref.read(memorizeProvider.notifier).toggle();
    } else if (key == LogicalKeyboardKey.comma) {
      context.goNamed(Routes.settings.name);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// Leaves one thing at a time.
  KeyEventResult _onEscape() {
    if (_isTyping) {
      FocusManager.instance.primaryFocus?.unfocus();
    } else if (ref.read(homeControllerProvider).isShowMenu) {
      ref.read(homeControllerProvider.notifier).toggleMenu();
    } else if (ref.read(homePanelProvider).panel != null) {
      ref.read(homePanelProvider.notifier).close();
    } else if (ref.read(memorizeProvider).isOn) {
      ref.read(memorizeProvider.notifier).stop();
    } else if (ref.read(fullScreenProvider)) {
      ref.read(fullScreenProvider.notifier).toggle();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      node: _scope,
      autofocus: true,
      onKeyEvent: _onKey,
      child: widget.child,
    );
  }
}
