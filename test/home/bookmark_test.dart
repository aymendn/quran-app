import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/home/presentation/bookmark_controller.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ProviderContainer container;
  int? saved() => container.read(sharedPreferencesProvider).getBookmark();
  int? movedFrom() => container.read(movedBookmarkProvider);
  void tap() => container.read(bookmarkControllerProvider.notifier).toggle();
  void turnTo(int page) =>
      container.read(homeControllerProvider.notifier).setCurrentPage(page);

  Future<void> start(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    await SharedPreferencesService.init();
    container = ProviderContainer.test();
    container.listen(movedBookmarkProvider, (_, _) {});
  }

  test('one tap saves the page, another removes it', () async {
    await start({'pageNumber': 77});
    tap();
    expect((saved(), movedFrom()), (77, null));
    tap();
    expect(saved(), null);
  });

  test('a second tap takes the bookmark back to where it was', () async {
    await start({'pageNumber': 77, 'bookmark': 50});
    tap();
    expect((saved(), movedFrom()), (77, 50));
    tap();
    expect((saved(), movedFrom()), (50, null));
  });

  test('a move stays once the page is turned', () async {
    await start({'pageNumber': 77, 'bookmark': 50});
    tap();
    turnTo(78);
    await container.pump();
    turnTo(77);
    expect((saved(), movedFrom()), (77, null));
    tap();
    expect(saved(), null);
  });
}
