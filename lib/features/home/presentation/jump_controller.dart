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

  /// Whether the notice waits for [startTimer].
  bool _isHeld = false;

  @override
  Jump? build() {
    ref.onDispose(() => _timer?.cancel());
    ref.listen(currentPageProvider, (_, page) {
      if (state != null && state!.page != page) clear();
    });
    return null;
  }

  /// With [hold], the notice stays until [startTimer], for when something
  /// covers it. Until then, more jumps still lead back to the first page.
  void goTo(int page, {required String label, bool hold = false}) {
    final held = _isHeld ? state : null;
    final int from = held?.from ?? ref.read(currentPageProvider);
    ref.read(homeControllerProvider.notifier).goToPage(page);

    _timer?.cancel();
    state = (label: label, page: page, from: from);
    _isHeld = hold;
    if (!hold) _timer = Timer(_visibleFor, clear);
  }

  /// Shows a held notice for the usual time from now.
  void startTimer() {
    if (!_isHeld) return;
    _isHeld = false;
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
    _isHeld = false;
    state = null;
  }
}
