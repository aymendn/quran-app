import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/common_widgets/async_value_builder.dart';
import 'package:quran_app/common_widgets/brand/entrance.dart';
import 'package:quran_app/common_widgets/custom_app_bar.dart';
import 'package:quran_app/common_widgets/custom_button.dart';
import 'package:quran_app/common_widgets/custom_loading.dart';
import 'package:quran_app/common_widgets/custom_scaffold.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/extensions/screen_utils_extensions.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/onboarding/presentation/choose_riwayah/riwayah_select.dart';
import 'package:quran_app/features/onboarding/presentation/onboarding_controller.dart';
import 'package:quran_app/i18n/strings.g.dart';

class ChooseRiwayahScreen extends ConsumerWidget {
  const ChooseRiwayahScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(onboardingControllerProvider);
    final notifier = ref.read(onboardingControllerProvider.notifier);
    final riwayahs = ref.watch(catalogByTypeProvider(ContentType.riwayah));
    final selected =
        riwayahs.value?.where((item) => item.id == selectedId).firstOrNull;

    return CustomScaffold(
      appBar: CustomAppBar(
        title: context.t.chooseRiwayah,
      ),
      body: Column(
        children: [
          Expanded(
            child: AsyncValueBuilder<List<ContentItem>>(
              value: riwayahs,
              data: (riwayahList) {
                return ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  itemCount: riwayahList.length,
                  separatorBuilder: (_, _) => 8.gapH,
                  itemBuilder: (BuildContext context, int index) {
                    final riwayah = riwayahList[index];
                    return Entrance(
                      index: index,
                      delay: const Duration(milliseconds: 80),
                      child: RiwayahSelect(
                        riwayah: riwayah,
                        isSelected: riwayah.id == selectedId,
                        onSelected: () => notifier.select(riwayah.id),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CustomLoading()),
              onRefresh: () => ref.invalidate(catalogProvider),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: context.colorScheme.surface,
              border: Border(top: BorderSide(color: context.colors.stroke)),
            ),
            child: CustomButton(
              text: context.t.download,
              onPressed: selected == null
                  ? null
                  : () => notifier.download(selected),
              width: double.infinity,
            ),
          ),
        ],
      ),
    );
  }
}
