import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/theme/theme_controller.dart';

class SwitchThemeModeButton extends ConsumerWidget {
  const SwitchThemeModeButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: RotationTransition(
            turns: Tween(begin: -.25, end: 0.0).animate(animation),
            child: child,
          ),
        ),
        child: Icon(
          context.isDark
              ? Symbols.light_mode_rounded
              : Symbols.dark_mode_rounded,
          key: ValueKey(context.isDark),
        ),
      ),
      onPressed: ref.read(themeProvider.notifier).toggleThemeMode,
      tooltip: context.t.themeMode,
    );
  }
}
