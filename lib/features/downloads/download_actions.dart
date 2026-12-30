import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/features/downloads/download.dart';
import 'package:quran_app/features/downloads/download_manager.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// Pause, resume, retry and cancel buttons for the download called [id].
/// Shows only what makes sense at the moment.
class DownloadActions extends ConsumerWidget {
  const DownloadActions(this.id, {super.key, this.onCancel});

  final String id;

  /// Called after canceling.
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(downloadProvider(id).select((e) => e.status));
    final downloads = ref.read(downloadsProvider.notifier);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (status == DownloadStatus.running)
          IconButton(
            onPressed: () => downloads.pause(id),
            tooltip: context.t.pause,
            icon: const Icon(Symbols.pause),
          ),
        if (status == DownloadStatus.paused)
          IconButton(
            onPressed: () => downloads.resume(id),
            tooltip: context.t.resume,
            icon: const Icon(Symbols.play_arrow),
          ),
        if (status == DownloadStatus.failed)
          IconButton(
            onPressed: () => downloads.resume(id),
            tooltip: context.t.retry,
            icon: const Icon(Symbols.refresh),
          ),
        if (status == DownloadStatus.failed ||
            status.isActive && status != DownloadStatus.installing)
          IconButton(
            onPressed: () {
              downloads.cancel(id);
              onCancel?.call();
            },
            tooltip: context.t.cancel,
            icon: const Icon(Symbols.close),
          ),
      ],
    );
  }
}
