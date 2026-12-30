import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/common_widgets/options_sheet.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/theme/theme_controller.dart';

class ThemeModeTile extends StatelessWidget {
  const ThemeModeTile({super.key, this.contentPadding, this.shape});

  final EdgeInsetsGeometry? contentPadding;
  final ShapeBorder? shape;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(context.isDark ? Symbols.dark_mode : Symbols.light_mode),
      onTap: () => showOptionsSheet(context, const _ThemeModeSheet()),
      title: Text(context.t.themeMode),
      trailing: Text(context.themeAsText),
      contentPadding: contentPadding,
      shape: shape,
    );
  }
}

class _ThemeModeSheet extends ConsumerWidget {
  const _ThemeModeSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OptionsSheet<ThemeMode>(
      title: context.t.themeMode,
      selected: ref.watch(themeProvider),
      onSelected: ref.read(themeProvider.notifier).setThemeMode,
      options: [
        SheetOption(
          value: ThemeMode.light,
          title: context.t.light,
          leading: const Icon(Symbols.light_mode),
        ),
        SheetOption(
          value: ThemeMode.dark,
          title: context.t.dark,
          leading: const Icon(Symbols.dark_mode),
        ),
      ],
    );
  }
}
