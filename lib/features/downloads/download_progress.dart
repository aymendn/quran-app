import 'package:flutter/material.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/extensions/screen_utils_extensions.dart';
import 'package:quran_app/features/downloads/download.dart';
import 'package:quran_app/features/downloads/download_status_text.dart';

/// Says how an unfinished or failed [download] is going, above a progress bar.
class DownloadProgress extends StatelessWidget {
  const DownloadProgress(this.download, {super.key});

  final DownloadState download;

  @override
  Widget build(BuildContext context) {
    final errorColor =
        download.status == DownloadStatus.failed ? context.colors.error : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          download.displayText(context),
          style: errorColor == null ? null : TextStyle(color: errorColor),
        ),
        8.gapH,
        LinearProgressIndicator(value: download.barValue, color: errorColor),
      ],
    );
  }
}
