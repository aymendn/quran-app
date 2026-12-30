import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_app/assets/assets.gen.dart';
import 'package:quran_app/common_widgets/custom_button.dart';
import 'package:quran_app/common_widgets/custom_scaffold.dart';
import 'package:quran_app/common_widgets/scrollable_column.dart';
import 'package:quran_app/common_widgets/svg_icon.dart';
import 'package:quran_app/debug/logger.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/extensions/screen_utils_extensions.dart';
import 'package:quran_app/features/settings/presentation/appearance/language_tile.dart';
import 'package:quran_app/features/settings/presentation/appearance/theme_mode_tile.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/router/routes.dart';
import 'package:quran_app/utils/io.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    logger.fine(IO.supportFolderPath);

    final tilePadding = EdgeInsets.symmetric(horizontal: 4.w);
    final tileShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );

    return CustomScaffold(
      appBar: AppBar(toolbarHeight: 0),
      body: ScrollableColumn(
        constraintMinHeight: true,
        crossAxisAlignment: CrossAxisAlignment.center,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 28.h),
        children: [
          const Spacer(),
          SvgIcon(
            Assets.icons.logo.path,
            size: 170.r,
            color: context.colors.logo,
          ),
          const Spacer(),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              context.t.downloadRequired,
              style: context.textTheme.titleLarge,
            ),
          ),
          4.gapH,
          Text(
            context.t.fileDownloadMessage,
            style: context.textTheme.labelMedium,
          ),
          16.gapH,
          ThemeModeTile(contentPadding: tilePadding, shape: tileShape),
          LanguageTile(contentPadding: tilePadding, shape: tileShape),
          12.gapH,
          CustomButton(
            text: context.t.next,
            onPressed: () => context.goNamed(Routes.chooseRiwayah.name),
            width: double.infinity,
          ),
        ],
      ),
    );
  }
}
