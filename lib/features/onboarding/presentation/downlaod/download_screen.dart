import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/common_widgets/brand/brand_logo.dart';
import 'package:quran_app/common_widgets/brand/entrance.dart';
import 'package:quran_app/common_widgets/custom_scaffold.dart';
import 'package:quran_app/common_widgets/scrollable_column.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/extensions/screen_utils_extensions.dart';
import 'package:quran_app/features/downloads/download.dart';
import 'package:quran_app/features/downloads/download_actions.dart';
import 'package:quran_app/features/downloads/download_manager.dart';
import 'package:quran_app/features/downloads/download_status_text.dart';
import 'package:quran_app/features/onboarding/presentation/onboarding_controller.dart';
import 'package:quran_app/features/onboarding/presentation/widgets/azkar_slider.dart';
import 'package:quran_app/features/onboarding/presentation/widgets/download_progress_bar.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/router/routes.dart';

class DownloadScreen extends HookConsumerWidget {
  const DownloadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(onboardingControllerProvider) ?? '';
    final download = ref.watch(downloadProvider(id));

    // It may finish while the app is closed or in the background, so check now
    // as well as later.
    useEffect(() {
      if (download.status == DownloadStatus.installed) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) context.goNamed(Routes.home.name);
        });
      }
      return null;
    }, [download.status]);

    // Canceled from the notification
    ref.listen(downloadProvider(id), (previous, next) {
      if (next.status == DownloadStatus.none) {
        context.goNamed(Routes.chooseRiwayah.name);
      }
    });

    return CustomScaffold(
      appBar: AppBar(toolbarHeight: 0),
      body: ScrollableColumn(
        constraintMinHeight: true,
        crossAxisAlignment: CrossAxisAlignment.center,
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        children: [
          SizedBox(height: context.height * .08),
          LogoProgress(
            size: 120,
            progress: switch (download.status) {
              DownloadStatus.installing || DownloadStatus.installed => 1,
              _ => download.progress,
            },
          ),
          40.gapH,
          Entrance(
            index: 0,
            delay: const Duration(milliseconds: 120),
            child: Text(
              context.t.downloadWaitingMessage,
              style: context.textTheme.labelSmall,
            ),
          ),
          16.gapH,
          const Entrance(
            index: 1,
            delay: Duration(milliseconds: 120),
            child: AzkarSlider(),
          ),
          24.gapH,
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Text(
                  download.displayText(context),
                  style: context.textTheme.labelSmall?.copyWith(
                    color: download.status == DownloadStatus.failed
                        ? context.colors.error
                        : null,
                  ),
                ),
              ),
              DownloadActions(id),
            ],
          ),
          4.gapH,
          DownloadProgressBar(progress: download.barValue),
        ],
      ),
    );
  }
}
