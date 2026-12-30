import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/home/presentation/home_controller.dart';

/// Where the reader just went from the index, and the page they left.
typedef Jump = ({String label, int page, int from});

final jumpControllerProvider =
    NotifierProvider<JumpController, Jump?>(JumpController.new);

class JumpController extends Notifier<Jump?> {
  static const _visibleFor = Duration(seconds: 8);
  Timer? _timer;

  @override
  Jump? build() {
    ref.onDispose(() => _timer?.cancel());
    ref.listen(currentPageProvider, (_, page) {
      if (state != null && state!.page != page) clear();
    });
    return null;
  }

  void goTo(int page, {required String label}) {
    final from = ref.read(currentPageProvider);
    ref.read(homeControllerProvider.notifier).goToPage(page);

    _timer?.cancel();
    state = (label: label, page: page, from: from);
    _timer = Timer(_visibleFor, clear);
  }

  void goBack() {
    final jump = state;
    if (jump == null) return;
    clear();
    ref.read(homeControllerProvider.notifier).goToPage(jump.from);
  }

  void clear() {
    _timer?.cancel();
    state = null;
  }
}
