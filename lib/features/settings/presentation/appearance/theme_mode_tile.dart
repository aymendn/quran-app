import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/common_widgets/options_sheet.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/theme/theme_controller.dart';

class ThemeModeTile extends ConsumerWidget {
  const ThemeModeTile({super.key, this.contentPadding, this.shape});

  final EdgeInsetsGeometry? contentPadding;
  final ShapeBorder? shape;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: Icon(context.isDark ? Symbols.dark_mode : Symbols.light_mode),
      onTap: () => showThemeSheet(context),
      title: Text(context.t.themeMode),
      trailing: Text(_name(context, ref.watch(themeProvider))),
      contentPadding: contentPadding,
      shape: shape,
    );
  }
}

Future<void> showThemeSheet(BuildContext context) =>
    showOptionsSheet(context, const _ThemeSheet());

String _name(BuildContext context, AppThemeOption option) => switch (option) {
      AppThemeOption.light => context.t.light,
      AppThemeOption.sepia => context.t.sepia,
      AppThemeOption.darkWhitePages => context.t.darkWhitePages,
      AppThemeOption.dark => context.t.dark,
    };

class _ThemeSheet extends ConsumerWidget {
  const _ThemeSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OptionsSheet<AppThemeOption>(
      title: context.t.themeMode,
      selected: ref.watch(themeProvider),
      onSelected: ref.read(themeProvider.notifier).choose,
      options: [
        for (final option in AppThemeOption.values)
          SheetOption(
            value: option,
            title: _name(context, option),
            leading: _Preview(option),
          ),
      ],
    );
  }
}

/// A small page in the colors of the app around it.
class _Preview extends StatelessWidget {
  const _Preview(this.option);

  final AppThemeOption option;

  @override
  Widget build(BuildContext context) {
    final colors = option.colors;
    final ink = colors.invertsQuranPage ? Colors.white : Colors.black;
    return Container(
      width: 32,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.colors.strokeDarker),
      ),
      child: Container(
        width: 16,
        height: 24,
        color: colors.quranPageBackground,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var line = 0; line < 4; line++)
              Container(
                width: 10,
                height: 1.5,
                color: ink.withValues(alpha: .6),
              ),
          ],
        ),
      ),
    );
  }
}
