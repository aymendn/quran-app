import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';

/// The saved page, if any.
final bookmarkControllerProvider =
    NotifierProvider<BookmarkController, int?>(BookmarkController.new);

/// The page the bookmark was just moved from, as long as this can be undone:
/// until the reader leaves the page or closes the controls.
final movedBookmarkProvider =
    NotifierProvider<MovedBookmark, int?>(MovedBookmark.new);

class BookmarkController extends Notifier<int?> {
  @override
  int? build() => ref.read(sharedPreferencesProvider).getBookmark();

  /// Saves the current page. A second tap always takes the first one back.
  void toggle() {
    final page = ref.read(currentPageProvider);
    final movedFrom = ref.read(movedBookmarkProvider);

    if (state == page) {
      _save(movedFrom);
      ref.read(movedBookmarkProvider.notifier).set(null);
    } else {
      ref.read(movedBookmarkProvider.notifier).set(state);
      _save(page);
    }
  }

  void _save(int? page) {
    state = page;
    ref.read(sharedPreferencesProvider).setBookmark(page);
  }
}

class MovedBookmark extends Notifier<int?> {
  @override
  int? build() {
    // Starts over with each of these
    ref.watch(currentPageProvider);
    ref.watch(homeControllerProvider.select((home) => home.isShowMenu));
    return null;
  }

  void set(int? page) => state = page;
}
