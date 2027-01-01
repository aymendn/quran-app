import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/common_widgets/custom_scaffold.dart';
import 'package:quran_app/common_widgets/scrollable_column.dart';
import 'package:quran_app/features/home/presentation/widgets/shortcuts_dialog.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/settings/presentation/about/app_mark.dart';
import 'package:quran_app/features/settings/presentation/appearance/accent_tile.dart';
import 'package:quran_app/features/settings/presentation/appearance/language_tile.dart';
import 'package:quran_app/features/settings/presentation/appearance/page_flip_tile.dart';
import 'package:quran_app/features/settings/presentation/appearance/theme_mode_tile.dart';
import 'package:quran_app/features/wird/wird_widgets.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/layout/input.dart';
import 'package:quran_app/layout/window_card.dart';
import 'package:quran_app/router/routes.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final riwayah = ref.watch(activeRiwayahProvider);

    return CustomScaffold(
      appBar: AppBar(
        leading: WindowCard.isUsed(context) ? const CloseButton() : null,
        title: Text(context.t.settings),
      ),
      body: ScrollableColumn(
        constraintMinHeight: true,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const ThemeModeTile(),
          const AccentTile(),
          const LanguageTile(),
          const PageFlipTile(),
          const WirdTile(),

          // Manage Riwayah
          ListTile(
            leading: const Icon(Symbols.menu_book),
            onTap: () => context.pushNamed(Routes.manageRiwayah.name),
            title: Text(context.t.manageRiwayah),
            subtitle: riwayah == null
                ? null
                : Text(riwayah.name.displayText(context)),
            trailing: const Icon(Icons.chevron_right),
          ),

          // Manage Tafsir
          ListTile(
            leading: const Icon(Symbols.book),
            onTap: () => context.pushNamed(Routes.manageTafsir.name),
            title: Text(context.t.manageTafsir),
            trailing: const Icon(Icons.chevron_right),
          ),

          if (isDesktop)
            ListTile(
              leading: const Icon(Symbols.keyboard),
              onTap: () => showShortcuts(context),
              title: Text(context.t.shortcuts.title),
              trailing: const Icon(Icons.chevron_right),
            ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: AppMark(),
          ),
        ],
      ),
    );
  }
}
