import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/layout/window_layout.dart';

class SheetOption<T> {
  const SheetOption({
    required this.value,
    required this.title,
    this.subtitle,
    this.leading,
  });

  final T value;
  final String title;
  final String? subtitle;

  /// An icon or a color sample, for example.
  final Widget? leading;
}

/// A bottom sheet to pick one of a few options, or a small dialog on a large
/// window. A tap applies the option at once: there is nothing to confirm.
///
/// Wrap it in a widget that watches the current value, and open that:
///
/// ```dart
/// class ChooseThemeSheet extends ConsumerWidget {
///   Widget build(context, ref) => OptionsSheet<ThemeMode>(
///     title: context.t.themeMode,
///     selected: ref.watch(themeProvider),
///     onSelected: ref.read(themeProvider.notifier).setThemeMode,
///     options: [...],
///   );
/// }
///
/// showOptionsSheet(context, const ChooseThemeSheet());
/// ```
class OptionsSheet<T> extends StatefulWidget {
  const OptionsSheet({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.closeOnSelect = true,
  });

  final String title;
  final List<SheetOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  /// Turn it off when people will want to try several options.
  final bool closeOnSelect;

  @override
  State<OptionsSheet<T>> createState() => _OptionsSheetState<T>();
}

class _OptionsSheetState<T> extends State<OptionsSheet<T>> {
  var _isClosing = false;

  Future<void> _select(T value) async {
    if (_isClosing) return;
    if (value != widget.selected) {
      HapticFeedback.selectionClick();
      widget.onSelected(value);
    }
    if (!widget.closeOnSelect) return;

    // Leave time to see the mark move
    _isClosing = true;
    await Future<void>.delayed(280.ms);
    // It may have been dismissed meanwhile, and must not close another route
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isStill = MediaQuery.disableAnimationsOf(context);

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Semantics(
              header: true,
              child: Text(widget.title, style: context.textTheme.titleMedium),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              child: Column(
                children: [
                  for (final (index, option) in widget.options.indexed)
                    _OptionTile(
                      option,
                      isSelected: option.value == widget.selected,
                      onTap: () => _select(option.value),
                    )
                        .animate(
                          autoPlay: !isStill,
                          value: isStill ? 1 : null,
                          delay: (80 + 35 * index).ms,
                        )
                        .fadeIn(duration: 220.ms)
                        .slideY(
                          begin: .35,
                          duration: 320.ms,
                          curve: Curves.easeOutCubic,
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionTile<T> extends StatelessWidget {
  const _OptionTile(
    this.option, {
    required this.isSelected,
    required this.onTap,
  });

  final SheetOption<T> option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(14);

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: isSelected,
        button: true,
        child: AnimatedContainer(
          duration: 220.ms,
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: isSelected
                ? colors.textPrimary.withValues(alpha: .07)
                : colors.textPrimary.withValues(alpha: 0),
            borderRadius: radius,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(
                    children: [
                      if (option.leading case final leading?) ...[
                        leading,
                        const SizedBox(width: 14),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              option.title,
                              style: context.theme.listTileTheme.titleTextStyle,
                            ),
                            if (option.subtitle case final subtitle?)
                              Text(
                                subtitle,
                                style: context
                                    .theme.listTileTheme.subtitleTextStyle,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      AnimatedScale(
                        scale: isSelected ? 1 : 0,
                        duration: 260.ms,
                        curve:
                            isSelected ? Curves.easeOutBack : Curves.easeInCubic,
                        child: Icon(
                          Icons.check_circle_rounded,
                          color: colors.accent,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens [sheet], usually a widget that builds an [OptionsSheet].
Future<void> showOptionsSheet(BuildContext context, Widget sheet) {
  if (WindowLayout.of(context).isLarge) {
    return showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: context.colors.menu,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.only(top: 20),
            child: sheet,
          ),
        ),
      ),
    );
  }

  final isStill = MediaQuery.disableAnimationsOf(context);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 520),
    sheetAnimationStyle: isStill
        ? AnimationStyle.noAnimation
        : AnimationStyle(
            duration: 380.ms,
            reverseDuration: 240.ms,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
    builder: (_) => sheet,
  );
}
