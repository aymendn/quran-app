import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/home/presentation/reader/reader_mode.dart';
import 'package:quran_app/features/wird/wird_controller.dart';

/// Counts the pages that stay on the screen for a while, so that passing by is
/// not reading.
class WirdTracker extends ConsumerStatefulWidget {
  const WirdTracker({super.key, required this.child});

  final Widget child;

  static const readingTime = Duration(seconds: 10);

  @override
  ConsumerState<WirdTracker> createState() => _WirdTrackerState();
}

class _WirdTrackerState extends ConsumerState<WirdTracker>
    with WidgetsBindingObserver {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _timer?.cancel();
      return;
    }
    ref.read(wirdProvider.notifier).refresh();
    _start();
  }

  void _start() {
    _timer?.cancel();
    if (ref.read(wirdProvider).days == null) return;
    _timer = Timer(WirdTracker.readingTime, () {
      // Another screen may be over the page
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return _start();
      ref.read(wirdProvider.notifier).addRead(ref.read(visiblePagesProvider));
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(visiblePagesProvider, (_, _) => _start());
    ref.listen(wirdProvider.select((wird) => wird.days), (_, _) => _start());
    return widget.child;
  }
}
