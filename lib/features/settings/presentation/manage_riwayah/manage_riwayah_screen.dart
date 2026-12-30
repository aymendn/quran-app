import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/common_widgets/async_value_builder.dart';
import 'package:quran_app/common_widgets/custom_app_bar.dart';
import 'package:quran_app/common_widgets/custom_loading.dart';
import 'package:quran_app/common_widgets/custom_scaffold.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/extensions/screen_utils_extensions.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/settings/presentation/manage_riwayah/riwayah_card.dart';
import 'package:quran_app/i18n/strings.g.dart';

/// Switches between riwayahs, downloads more and deletes them.
class ManageRiwayahScreen extends ConsumerWidget {
  const ManageRiwayahScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScaffold(
      appBar: CustomAppBar(
        title: context.t.manageRiwayah,
      ),
      body: AsyncValueBuilder<List<ContentItem>>(
        value: ref.watch(riwayahsProvider),
        data: (riwayahs) {
          // The qualities of a riwayah go together, under its name
          final groups = <String, List<ContentItem>>{};
          for (final riwayah in riwayahs) {
            groups.putIfAbsent(riwayah.name.arabic, () => []).add(riwayah);
          }

          return ListView(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            children: [
              for (final group in groups.values) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
                  child: Text(
                    group.first.name.displayText(context),
                    style: context.textTheme.titleMedium,
                  ),
                ),
                for (final riwayah in group) ...[
                  RiwayahCard(riwayah, key: ValueKey(riwayah.id)),
                  8.gapH,
                ],
              ],
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  context.t.manageRiwayahHint,
                  style: context.textTheme.bodySmall
                      ?.copyWith(color: context.colors.label),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CustomLoading()),
        onRefresh: () => ref.invalidate(catalogProvider),
      ),
    );
  }
}
