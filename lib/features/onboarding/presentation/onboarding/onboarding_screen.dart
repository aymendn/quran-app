import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_app/common_widgets/brand/brand_logo.dart';
import 'package:quran_app/common_widgets/brand/entrance.dart';
import 'package:quran_app/common_widgets/custom_button.dart';
import 'package:quran_app/common_widgets/custom_scaffold.dart';
import 'package:quran_app/common_widgets/scrollable_column.dart';
import 'package:quran_app/debug/logger.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/extensions/screen_utils_extensions.dart';
import 'package:quran_app/features/settings/presentation/appearance/language_tile.dart';
import 'package:quran_app/features/settings/presentation/appearance/theme_mode_tile.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/layout/window_layout.dart';
import 'package:quran_app/router/routes.dart';
import 'package:quran_app/utils/io.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  /// The launch animation is about to end then.
  static const _delay = Duration(milliseconds: 380);

  @override
  Widget build(BuildContext context) {
    logger.fine(IO.supportFolderPath);

    final tilePadding = EdgeInsets.symmetric(horizontal: 4);
    final tileShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );

    final isShort = WindowLayout.of(context).isShort;

    Widget entrance(int index, Widget child) =>
        Entrance(index: index, delay: _delay, child: child);

    return CustomScaffold(
      appBar: AppBar(toolbarHeight: 0),
      body: ScrollableColumn(
        constraintMinHeight: true,
        crossAxisAlignment: CrossAxisAlignment.center,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 28),
        children: [
          const Spacer(),
          BrandLogo(size: isShort ? 96 : 170, delay: _delay),
          20.gapH,
          entrance(
            0,
            Text(context.t.appName, style: context.textTheme.headlineMedium),
          ),
          28.gapH,
          const Spacer(),
          entrance(
            1,
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                context.t.downloadRequired,
                style: context.textTheme.titleLarge,
              ),
            ),
          ),
          4.gapH,
          entrance(
            2,
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                context.t.fileDownloadMessage,
                style: context.textTheme.labelMedium,
              ),
            ),
          ),
          16.gapH,
          entrance(
            3,
            ThemeModeTile(contentPadding: tilePadding, shape: tileShape),
          ),
          entrance(
            4,
            LanguageTile(contentPadding: tilePadding, shape: tileShape),
          ),
          12.gapH,
          entrance(
            5,
            CustomButton(
              text: context.t.next,
              onPressed: () => context.goNamed(Routes.chooseRiwayah.name),
              width: double.infinity,
            ),
          ),
        ],
      ),
    );
  }
}
