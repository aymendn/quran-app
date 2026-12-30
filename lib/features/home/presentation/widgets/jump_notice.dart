import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/features/home/presentation/jump_controller.dart';
import 'package:quran_app/features/home/presentation/reader/reader_mode.dart';
import 'package:quran_app/features/home/presentation/widgets/animated_show_hide.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// Says which verse to look for after a jump, and leads back to the page before.
class JumpNotice extends ConsumerWidget {
  const JumpNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jump = ref.watch(jumpControllerProvider);
    final isMenuOpen =
        ref.watch(homeControllerProvider.select((home) => home.isShowMenu));

    return AnimatedShowHide(
      direction: AnimationDirection.appearFromBottom,
      isShow: jump != null && !isMenuOpen,
      child: jump == null
          ? const SizedBox.shrink()
          : Center(
              child: Container(
                padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
                decoration: BoxDecoration(
                  color: context.colors.overlay,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          jump.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall
                              ?.copyWith(color: context.colors.onOverlay),
                        ),
                      ),
                    ),
                    if (!ref.watch(visiblePagesProvider).contains(jump.from))
                      TextButton.icon(
                        onPressed:
                            ref.read(jumpControllerProvider.notifier).goBack,
                        style: TextButton.styleFrom(
                          foregroundColor: context.colors.onOverlay,
                        ),
                        icon: Icon(Symbols.undo_rounded, size: 18),
                        label: Text(
                          context.t.backToPage(n: jump.from),
                          style: context.textTheme.labelSmall
                              ?.copyWith(color: context.colors.onOverlay),
                        ),
                      )
                    else
                      const SizedBox(width: 12),
                  ],
                ),
              ),
            ),
    );
  }
}
