import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/common_widgets/async_value_builder.dart';
import 'package:quran_app/common_widgets/custom_loading.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/extensions/screen_utils_extensions.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_bottom_sheet.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_controller.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_provider.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_section.dart';
import 'package:quran_app/features/tafsir/presentation/verse_widget.dart';
import 'package:quran_app/utils/constants.dart';

class TafsirContent extends ConsumerWidget {
  const TafsirContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scrollController = ref.watch(scrollControllerProvider);
    final notifier = ref.read(tafsirControllerProvider.notifier);

    return PageView.builder(
      itemCount: Constants.versesCount,
      controller: notifier.pageController,
      onPageChanged: notifier.onPageChanged,
      reverse: context.isLtr,
      itemBuilder: (context, index) {
        return SingleChildScrollView(
          controller: scrollController,
          primary: false,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: _VersePage(index: index),
        );
      },
    );
  }
}

class _VersePage extends ConsumerWidget {
  const _VersePage({required this.index});

  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(verseTafsirProvider(index));
    if (page.value case (:final verse, :final tafsirs)) {
      return Column(
        children: [
          VerseWidget(verse: verse),
          24.gapH,
          TafsirSection(tafsirs: tafsirs),
        ],
      );
    }

    return AsyncValueBuilder(
      value: page,
      onRefresh: () => ref.invalidate(verseTafsirProvider(index)),
      // It mostly takes a few milliseconds, where a spinner would only flicker
      loading: () => Center(
        child: CustomLoading(size: 30, strokeWidth: 3)
            .animate(delay: 300.ms)
            .fadeIn(),
      ),
      data: (_) => const SizedBox.shrink(),
    );
  }
}
