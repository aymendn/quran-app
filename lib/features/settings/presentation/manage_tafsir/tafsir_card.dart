import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/common_widgets/confirm_delete_dialog.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/extensions/screen_utils_extensions.dart';
import 'package:quran_app/features/downloads/download.dart';
import 'package:quran_app/features/downloads/download_actions.dart';
import 'package:quran_app/features/downloads/download_manager.dart';
import 'package:quran_app/features/downloads/download_status_text.dart';
import 'package:quran_app/features/library/content_item.dart';

class TafsirCard extends ConsumerWidget {
  const TafsirCard(this.tafsir, {super.key});

  final ContentItem tafsir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final download = ref.watch(downloadProvider(tafsir.id));
    final downloads = ref.read(downloadsProvider.notifier);
    final isInstalled = download.isInstalled;
    final hasFailed = download.status == DownloadStatus.failed;
    final isBusy = download.status.isActive || hasFailed;

    void onDelete() {
      context.customWidgetDialog(
        ConfirmDeleteDialog(onConfirm: () => downloads.delete(tafsir.id)),
      );
    }

    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
        side: BorderSide(
          color: isInstalled
              ? context.colors.strokeDarker
              : context.colors.stroke,
        ),
      ),
      selected: isInstalled,
      selectedTileColor: context.colors.surfaceContainer,
      selectedColor: context.colors.textPrimary,
      leading: Icon(
        isInstalled ? Icons.check_circle_rounded : Icons.circle_outlined,
        color: isInstalled ? context.colors.accent : context.colors.label,
        size: 24.rm,
      ),
      onTap: isInstalled || isBusy
          ? null
          : () => downloads.start(tafsir.toDownload()),
      title: Text(tafsir.name.displayText(context)),
      subtitle: isBusy
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  download.displayText(context),
                  style: hasFailed
                      ? TextStyle(color: context.colors.error)
                      : null,
                ),
                8.gapH,
                LinearProgressIndicator(
                  value: download.barValue,
                  color: hasFailed ? context.colors.error : null,
                ),
              ],
            )
          : Text(tafsir.description.displayText(context)),
      trailing: switch (download) {
        _ when isBusy => DownloadActions(tafsir.id),
        _ when isInstalled => IconButton.filledTonal(
            onPressed: onDelete,
            icon: const Icon(Symbols.delete),
            color: context.colors.error,
            iconSize: 20.rm,
          ),
        _ => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.download_rounded, size: 18.rm),
              6.gapH,
              Text(tafsir.sizeText),
            ],
          ),
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
    );
  }
}
