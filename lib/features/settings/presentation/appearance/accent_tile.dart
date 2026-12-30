import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/common_widgets/options_sheet.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/theme/accent_controller.dart';
import 'package:quran_app/theme/colors.dart';

class AccentTile extends StatelessWidget {
  const AccentTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Symbols.palette),
      onTap: () => showOptionsSheet(context, const _AccentSheet()),
      title: Text(context.t.color),
      trailing: _Swatch(context.colors.accent, size: 22),
    );
  }
}

class _AccentSheet extends ConsumerWidget {
  const _AccentSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final system = ref.watch(systemAccentProvider);
    final option = ref.watch(accentOptionProvider);
    final t = context.t.colors;

    Widget swatch(AccentColors colors) =>
        _Swatch(context.isDark ? colors.dark : colors.light);

    return OptionsSheet<AccentOption>(
      title: context.t.color,
      closeOnSelect: false,
      // What is really used if the device has no colors anymore
      selected: option.colors == null && system == null
          ? AccentOption.emerald
          : option,
      onSelected: ref.read(accentOptionProvider.notifier).choose,
      options: [
        for (final option in AccentOption.values)
          if (option.colors ?? system case final colors?)
            SheetOption(
              value: option,
              title: switch (option) {
                AccentOption.emerald => t.emerald,
                AccentOption.blue => t.blue,
                AccentOption.orange => t.orange,
                AccentOption.monochrome => t.monochrome,
                AccentOption.adaptive => t.adaptive,
              },
              subtitle: switch (option) {
                AccentOption.emerald => t.emeraldHint,
                AccentOption.adaptive => t.adaptiveHint,
                _ => null,
              },
              leading: swatch(colors),
            ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.color, {this.size = 28});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
