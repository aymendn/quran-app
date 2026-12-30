import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/memorize/data/mushaf_lines_provider.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// All the keys of `home_shortcuts.dart`.
Future<void> showShortcuts(BuildContext context) => showDialog<void>(
      context: context,
      builder: (_) => const _ShortcutsDialog(),
    );

class _ShortcutsDialog extends ConsumerWidget {
  const _ShortcutsDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final isMac = defaultTargetPlatform == TargetPlatform.macOS;
    final command = isMac ? '⌘' : 'Ctrl';
    final canMemorize = ref.watch(hasMushafLinesProvider);

    final groups = <(String?, List<(String, List<String>)>)>[
      (
        null,
        [
          (t.nextPage, ['←']),
          (t.previousPage, ['→']),
          (t.shortcuts.down, [t.shortcuts.space]),
          (t.shortcuts.up, [isMac ? '⇧' : 'Shift', t.shortcuts.space]),
          (t.search, [command, 'F']),
          (t.index, [command, 'I']),
          (t.tafsir, [command, 'T']),
          (t.bookmark, [command, 'D']),
          (t.settings, [command, ',']),
          (t.fullScreen, isMac ? ['⌃', '⌘', 'F'] : ['F11']),
          (t.shortcuts.close, ['Esc']),
          (t.shortcuts.title, ['?']),
        ],
      ),
      if (canMemorize)
        (
          t.memorize.title,
          [
            (t.shortcuts.startStop, [command, 'R']),
            (t.shortcuts.showNext, [t.shortcuts.space]),
            (t.memorize.hideLast, ['↑']),
          ],
        ),
    ];

    return Dialog(
      backgroundColor: context.colors.menu,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.shortcuts.title, style: context.textTheme.titleMedium),
              const SizedBox(height: 12),
              for (final (title, rows) in groups) ...[
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 4),
                    child: Text(
                      title,
                      style: TextStyle(
                        color: context.colors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                for (final (label, keys) in rows) _Row(label, keys),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.keys);

  final String label;
  final List<String> keys;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        spacing: 16,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: colors.textPrimary, fontSize: 14),
            ),
          ),
          Row(
            // Keys are pressed in this order in Arabic too
            textDirection: TextDirection.ltr,
            spacing: 4,
            children: [
              for (final key in keys)
                Container(
                  constraints: const BoxConstraints(minWidth: 26),
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    border: Border.all(color: colors.stroke),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    key,
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 13,
                      height: 1.2,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
