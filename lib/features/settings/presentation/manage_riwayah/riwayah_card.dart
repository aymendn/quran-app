import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/common_widgets/confirm_delete_dialog.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/extensions/screen_utils_extensions.dart';
import 'package:quran_app/features/downloads/download.dart';
import 'package:quran_app/features/downloads/download_actions.dart';
import 'package:quran_app/features/downloads/download_manager.dart';
import 'package:quran_app/features/downloads/download_progress.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// One quality of a riwayah. Tapping it downloads it, or reads with it once it
/// is on the device.
class RiwayahCard extends ConsumerWidget {
  const RiwayahCard(this.riwayah, {super.key});

  final ContentItem riwayah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = riwayah.id;
    final download = ref.watch(downloadProvider(id));
    final downloads = ref.read(downloadsProvider.notifier);
    final isActive =
        ref.watch(activeRiwayahProvider.select((active) => active?.id == id));
    final isInstalled = download.isInstalled;
    final isBusy = download.status.isActive ||
        download.status == DownloadStatus.failed;

    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
        side: BorderSide(
          color:
              isActive ? context.colors.strokeDarker : context.colors.stroke,
        ),
      ),
      selected: isActive,
      selectedTileColor: context.colors.surfaceContainer,
      selectedColor: context.colors.textPrimary,
      leading: Icon(
        switch (isInstalled) {
          _ when isActive => Icons.check_circle_rounded,
          true => Icons.circle_outlined,
          false => Icons.download_rounded,
        },
        color: isActive ? context.colors.accent : context.colors.label,
        size: 24.rm,
      ),
      onTap: switch (isInstalled) {
        _ when isActive => null,
        true => () => ref.read(chosenRiwayahProvider.notifier).choose(id),
        false when isBusy => null,
        false => () => downloads.start(riwayah.toDownload()),
      },
      title: Text(riwayah.qualityDisplayText(context)),
      subtitle: switch (isInstalled) {
        _ when isBusy => DownloadProgress(download),
        _ when isActive => Text(context.t.readingNow),
        true => Text(context.t.tapToRead),
        false => null,
      },
      trailing: switch (isInstalled) {
        _ when isBusy => DownloadActions(id),
        // There must always be something to read, so switch before deleting
        true when !isActive => IconButton.filledTonal(
            onPressed: () => context.customWidgetDialog(
              ConfirmDeleteDialog(onConfirm: () => downloads.delete(id)),
            ),
            tooltip: context.t.confirmDelete,
            icon: const Icon(Symbols.delete),
            color: context.colors.error,
            iconSize: 20.rm,
          ),
        _ when riwayah.size > 0 => Text(riwayah.sizeText),
        _ => null,
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
    );
  }
}
