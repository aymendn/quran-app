import 'package:flutter/widgets.dart';
import 'package:quran_app/features/downloads/download.dart';
import 'package:quran_app/i18n/strings.g.dart';

extension DownloadStatusText on DownloadState {
  /// What is going on, e.g. "Downloading 42%".
  String displayText(BuildContext context) {
    final t = context.t;
    return switch (status) {
      DownloadStatus.none => '',
      DownloadStatus.installed => t.downloadFinished,
      DownloadStatus.queued => t.downloadQueued,
      DownloadStatus.running => '${t.downloading} $percent%',
      DownloadStatus.retrying => t.downloadRetrying,
      DownloadStatus.paused => '${t.downloadPaused} $percent%',
      DownloadStatus.installing => t.downloadInstalling,
      DownloadStatus.failed => switch (error) {
          DownloadError.network => t.downloadErrors.network,
          DownloadError.server => t.downloadErrors.server,
          DownloadError.storage => t.downloadErrors.storage,
          DownloadError.corrupted => t.downloadErrors.corrupted,
          null => t.downloadingErrorMessage,
        },
    };
  }

  /// For progress bars. Null while there is nothing to measure.
  double? get barValue => switch (status) {
        DownloadStatus.queued when progress == 0 => null,
        DownloadStatus.installing => null,
        _ => progress,
      };
}
