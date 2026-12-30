import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/utils/io.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ContentItem riwayah(String id) => ContentItem.fromJson({
        'id': id,
        'type': 'riwayah',
        'version': 1,
        'content': {'directory': id},
      });
  final hafs = riwayah('quran.hafs.low');
  final warsh = riwayah('quran.warsh.low');
  final old = riwayah('quran.old');

  ProviderContainer launch({
    required List<ContentItem> installed,
    List<ContentItem>? catalog,
  }) {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        installedProvider.overrideWith((ref, type) => installed),
        catalogProvider.overrideWith(
          (ref) => catalog ?? (throw Exception('offline')),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() async {
    IO.supportFolderPath = Directory.systemTemp.path;
    SharedPreferences.setMockInitialValues({'riwayah': hafs.id});
    await SharedPreferencesService.init();
  });

  test('switches riwayah at once, and remembers it', () {
    final container = launch(installed: [hafs, warsh]);
    final read = <String?>[];
    container.listen(
      activeRiwayahProvider,
      (_, riwayah) => read.add(riwayah?.numbering),
      fireImmediately: true,
    );

    container.read(chosenRiwayahProvider.notifier).choose(warsh.id);
    container.read(activeRiwayahProvider);
    expect(read, ['hafs', 'warsh']);

    final relaunched = launch(installed: [hafs, warsh]);
    expect(relaunched.read(activeRiwayahProvider), warsh);
  });

  test('lists the catalog, then what only the device has', () async {
    final container = launch(installed: [old, hafs], catalog: [hafs, warsh]);
    await container.read(catalogProvider.future);

    expect(container.read(riwayahsProvider).value, [hafs, warsh, old]);
  });

  test('still lists what is on the device without a catalog', () async {
    final container = launch(installed: [hafs]);
    await expectLater(
      container.read(catalogProvider.future),
      throwsException,
    );

    expect(container.read(riwayahsProvider).value, [hafs]);
    expect(launch(installed: []).read(riwayahsProvider).hasError, isTrue);
  });
}
