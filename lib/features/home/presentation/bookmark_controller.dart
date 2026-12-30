import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';

final bookmarkControllerProvider =
    NotifierProvider<BookmarkController, int?>(BookmarkController.new);

class BookmarkController extends Notifier<int?> {
  @override
  int? build() => ref.read(sharedPreferencesProvider).getBookmark();

  void setBookmark(int bookmark) {
    if (bookmark == state) {
      removeBookmark();
      return;
    }

    state = bookmark;
    ref.read(sharedPreferencesProvider).setBookmark(bookmark);
  }

  void removeBookmark() {
    state = null;
    ref.read(sharedPreferencesProvider).setBookmark(null);
  }

  void goToBookmark() {
    if (state != null) {
      ref.read(homeControllerProvider.notifier).goToPage(state!);
    }
  }
}
