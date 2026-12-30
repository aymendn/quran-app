import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/common_widgets/options_sheet.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/theme/brightness_controller.dart';
import 'package:quran_app/theme/colors.dart';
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
    showOptionsSheet(context, const _ThemeSheet(), isPreviewed: true);

String _name(BuildContext context, AppThemeOption option) => switch (option) {
      AppThemeOption.light => context.t.light,
      AppThemeOption.sepia => context.t.sepia,
      AppThemeOption.darkSepiaPages => context.t.darkSepiaPages,
      AppThemeOption.darkWhitePages => context.t.darkWhitePages,
      AppThemeOption.softDark => context.t.softDark,
      AppThemeOption.dark => context.t.dark,
    };

class _ThemeSheet extends ConsumerWidget {
  const _ThemeSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final warmth = ref.watch(warmthProvider);

    return OptionsSheet<AppThemeOption>(
      title: context.t.themeMode,
      closeOnSelect: false,
      selected: ref.watch(themeProvider),
      onSelected: ref.read(themeProvider.notifier).choose,
      options: [
        for (final option in AppThemeOption.values)
          SheetOption(
            value: option,
            title: _name(context, option),
            leading: _Preview(option.colorsWith(warmth: warmth)),
            detail: !option.hasYellowPages
                ? null
                : _LevelSlider(
                    label: context.t.warmth,
                    least: const _Paper(0),
                    most: const _Paper(1),
                    value: warmth,
                    onChanged: ref.read(warmthProvider.notifier).set,
                  ),
          ),
      ],
      footer: const Column(
        children: [_AutoSetting(), _BrightnessSetting()],
      ),
    );
  }
}

/// Changes the theme with the device. Each side keeps its own.
class _AutoSetting extends ConsumerWidget {
  const _AutoSetting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.autoTheme;
    final isAuto = ref.watch(isThemeAutoProvider);
    final isDeviceDark =
        isAuto && ref.watch(deviceBrightnessProvider) == Brightness.dark;

    return Column(
      children: [
        Divider(
          height: 17,
          indent: 12,
          endIndent: 12,
          color: context.colors.stroke,
        ),
        MergeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.title,
                        style: context.theme.listTileTheme.titleTextStyle,
                      ),
                      if (isAuto)
                        Text(
                          isDeviceDark ? t.dark : t.light,
                          style: context.theme.listTileTheme.subtitleTextStyle,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Switch(
                  value: isAuto,
                  onChanged: ref.read(themeProvider.notifier).setAuto,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Leaves the brightness to the device, or makes the app darker.
class _BrightnessSetting extends ConsumerWidget {
  const _BrightnessSetting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = ref.watch(appBrightnessProvider);
    final controller = ref.read(appBrightnessProvider.notifier);
    final colors = context.colors;

    return Column(
      children: [
        Divider(height: 17, indent: 12, endIndent: 12, color: colors.stroke),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.t.brightness,
                  style: context.theme.listTileTheme.titleTextStyle,
                ),
              ),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: colors.textSecondary,
                  selectedForegroundColor: colors.textPrimary,
                  selectedBackgroundColor:
                      colors.textPrimary.withValues(alpha: .09),
                  side: BorderSide(color: colors.strokeDarker),
                  textStyle: context.textTheme.bodySmall,
                ),
                segments: [
                  ButtonSegment(value: true, label: Text(context.t.auto)),
                  ButtonSegment(value: false, label: Text(context.t.custom)),
                ],
                selected: {brightness.isAuto},
                onSelectionChanged: (selected) =>
                    controller.setAuto(isAuto: selected.single),
              ),
            ],
          ),
        ),
        Expandable(
          isOpen: !brightness.isAuto,
          child: _LevelSlider(
            label: context.t.brightness,
            least: const Icon(Symbols.brightness_low),
            most: const Icon(Symbols.brightness_high),
            value: brightness.level,
            min: AppBrightness.minLevel,
            onChanged: controller.setLevel,
          ),
        ),
      ],
    );
  }
}

/// A slider between a picture of little and one of much.
class _LevelSlider extends StatelessWidget {
  const _LevelSlider({
    required this.label,
    required this.least,
    required this.most,
    required this.value,
    required this.onChanged,
    this.min = 0,
  });

  final String label;
  final Widget least;
  final Widget most;
  final double value;
  final double min;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: IconTheme.merge(
        data: IconThemeData(size: 20, color: colors.label),
        child: Row(
          children: [
            least,
            Expanded(
              child: MergeSemantics(
                child: Semantics(
                  label: label,
                  child: SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 4,
                      activeTrackColor: colors.accent,
                      inactiveTrackColor: colors.strokeDarker,
                      thumbColor: colors.accent,
                      overlayColor: colors.accent.withValues(alpha: .12),
                      overlayShape:
                          const RoundSliderOverlayShape(overlayRadius: 18),
                    ),
                    child: Slider(value: value, min: min, onChanged: onChanged),
                  ),
                ),
              ),
            ),
            most,
          ],
        ),
      ),
    );
  }
}

/// The paper at one end of the slider.
class _Paper extends StatelessWidget {
  const _Paper(this.warmth);

  final double warmth;

  @override
  Widget build(BuildContext context) => Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: AppColors.paper(warmth).quranPageBackground,
          shape: BoxShape.circle,
          border: Border.all(color: context.colors.strokeDarker),
        ),
      );
}

/// A small page in the colors of the app around it.
class _Preview extends StatelessWidget {
  const _Preview(this.colors);

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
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
