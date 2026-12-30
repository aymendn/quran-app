import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/debug/logger.dart';
import 'package:quran_app/features/downloads/download_manager.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/providers/dio_provider.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/utils/constants.dart';

/// Everything that can be downloaded. Falls back to the last copy when offline.
final catalogProvider = FutureProvider<List<ContentItem>>((ref) async {
  try {
    final response = await ref.watch(dioProvider).get<String>(
          Constants.catalogUrl,
          options: Options(responseType: ResponseType.plain),
        );
    final items = parseCatalog(response.data!);
    SharedPreferencesService.setCatalog(response.data!);
    return items;
  } catch (e, st) {
    logger.error('Could not load the catalog: $e', stackTrace: st);
    final cached = SharedPreferencesService.getCatalog();
    if (cached == null) rethrow;
    return parseCatalog(cached);
  }
});

List<ContentItem> parseCatalog(String source) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  final types = ContentType.values.asNameMap();
  return [
    for (final item in (json['items'] as List).cast<Map<String, dynamic>>())
      // skip types added after this version of the app
      if (types.containsKey(item['type'])) ContentItem.fromJson(item),
  ];
}

final catalogByTypeProvider =
    Provider.family<AsyncValue<List<ContentItem>>, ContentType>((ref, type) {
  return ref.watch(catalogProvider).whenData(
        (items) => items.where((item) => item.type == type).toList(),
      );
});

/// What is on the device, ready to use.
final installedProvider =
    Provider.family<List<ContentItem>, ContentType>((ref, type) {
  return ref.watch(_installedItemsProvider).items
      .where((item) => item.type == type)
      .toList();
});

/// Compared by content, so download progress doesn't rebuild the readers.
final _installedItemsProvider = Provider<_Items>((ref) {
  return _Items([
    for (final state in ref.watch(downloadsProvider).values)
      if (state.installed case final installed?)
        ContentItem.fromJson(installed.data),
  ]);
});

class _Items {
  const _Items(this.items);
  final List<ContentItem> items;

  @override
  bool operator ==(Object other) =>
      other is _Items &&
      other.items.length == items.length &&
      items.indexed.every((e) => other.items[e.$1] == e.$2);

  @override
  int get hashCode => Object.hashAll(items);
}

/// The riwayah to read: the chosen one, or any other on the device.
final activeRiwayahProvider = Provider<ContentItem?>((ref) {
  final riwayahs = ref.watch(installedProvider(ContentType.riwayah));
  final id = SharedPreferencesService.getRiwayah();
  return riwayahs.where((item) => item.id == id).firstOrNull ??
      riwayahs.firstOrNull;
});
