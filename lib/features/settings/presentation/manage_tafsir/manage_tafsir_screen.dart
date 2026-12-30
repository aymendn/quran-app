import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/common_widgets/async_value_builder.dart';
import 'package:quran_app/common_widgets/custom_app_bar.dart';
import 'package:quran_app/common_widgets/custom_loading.dart';
import 'package:quran_app/common_widgets/custom_scaffold.dart';
import 'package:quran_app/extensions/screen_utils_extensions.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/settings/presentation/manage_tafsir/tafsir_card.dart';
import 'package:quran_app/i18n/strings.g.dart';

class ManageTafsirScreen extends ConsumerWidget {
  const ManageTafsirScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScaffold(
      appBar: CustomAppBar(
        title: context.t.manageTafsir,
      ),
      body: AsyncValueBuilder<List<ContentItem>>(
        value: ref.watch(catalogByTypeProvider(ContentType.tafsir)),
        data: (tafsirs) {
          return ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            itemCount: tafsirs.length,
            separatorBuilder: (_, _) => 8.gapH,
            itemBuilder: (context, index) => TafsirCard(tafsirs[index]),
          );
        },
        loading: () => const Center(child: CustomLoading()),
        onRefresh: () => ref.invalidate(catalogProvider),
      ),
    );
  }
}
