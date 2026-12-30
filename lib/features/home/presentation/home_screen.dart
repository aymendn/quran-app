import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/widgets/bottom_menu_bar.dart';
import 'package:quran_app/features/home/presentation/widgets/jump_notice.dart';
import 'package:quran_app/features/home/presentation/widgets/pages_carousel.dart';
import 'package:quran_app/features/home/presentation/widgets/top_menu_bar.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMenuOpen =
        ref.watch(homeControllerProvider.select((home) => home.isShowMenu));
    final style = context.theme.appBarTheme.systemOverlayStyle;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The bars are dark in both themes, and reach behind the status bar
      value: isMenuOpen
          ? SystemUiOverlayStyle.light.copyWith(
              systemNavigationBarColor: context.colors.overlay,
            )
          : style ?? SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: context.colors.quranPageBackground,
        body: const Stack(
          children: [
            SafeArea(
              left: false,
              right: false,
              bottom: false,
              child: PagesCarousel(),
            ),
            Positioned(bottom: 0, left: 0, right: 0, child: BottomMenuBar()),
            Positioned(top: 0, left: 0, right: 0, child: TopMenuBar()),
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: JumpNotice(),
            ),
          ],
        ),
      ),
    );
  }
}
