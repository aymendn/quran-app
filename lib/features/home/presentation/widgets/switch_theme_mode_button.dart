import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/settings/presentation/appearance/theme_mode_tile.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// Opens the list of themes.
class SwitchThemeModeButton extends StatelessWidget {
  const SwitchThemeModeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        context.isDark ? Symbols.dark_mode_rounded : Symbols.light_mode_rounded,
      ),
      onPressed: () => showThemeSheet(context),
      tooltip: context.t.themeMode,
    );
  }
}
