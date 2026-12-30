import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/debug/logger.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

typedef SetAwake = Future<void> Function(bool isAwake);

/// Tells the system whether the screen may turn off.
final setAwakeProvider = Provider<SetAwake>(
  (ref) => (isAwake) => WakelockPlus.toggle(enable: isAwake),
);

/// Keeps the screen on while [child] is used. After a while without any touch
/// or key, or once the app is left, the screen may turn off again.
class KeepAwake extends ConsumerStatefulWidget {
  const KeepAwake({super.key, required this.child});

  final Widget child;

  /// Longer than anyone needs for a page.
  static const idleTime = Duration(minutes: 10);

  @override
  ConsumerState<KeepAwake> createState() => _KeepAwakeState();
}

class _KeepAwakeState extends ConsumerState<KeepAwake>
    with WidgetsBindingObserver {
  late final SetAwake _setAwake = ref.read(setAwakeProvider);
  Timer? _idle;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_onKey);
    _stayOn();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(_onKey);
    _letSleep();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      state == AppLifecycleState.resumed ? _stayOn() : _letSleep();

  bool _onKey(KeyEvent _) {
    _stayOn();
    // Only listens
    return false;
  }

  void _stayOn() {
    if (_idle == null) _tell(true);
    _idle?.cancel();
    _idle = Timer(KeepAwake.idleTime, _letSleep);
  }

  void _letSleep() {
    if (_idle == null) return;
    _idle!.cancel();
    _idle = null;
    _tell(false);
  }

  Future<void> _tell(bool isAwake) async {
    try {
      await _setAwake(isAwake);
    } on Exception catch (error) {
      // Some Linux desktops can't. Reading goes on.
      logger.fine('Could not keep the screen on: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _stayOn(),
      onPointerHover: (_) => _stayOn(),
      onPointerSignal: (_) => _stayOn(),
      child: widget.child,
    );
  }
}
