import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether this is a computer, whatever the size of its window.
bool get isDesktop => switch (defaultTargetPlatform) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux =>
        true,
      _ => false,
    };

/// Whether the app is used with a mouse: always on a computer, and on a tablet
/// as long as one is connected.
final hasMouseProvider =
    NotifierProvider<MouseDetector, bool>(MouseDetector.new);

class MouseDetector extends Notifier<bool> {
  @override
  bool build() {
    if (isDesktop) return true;
    final tracker = RendererBinding.instance.mouseTracker;
    void update() => state = tracker.mouseIsConnected;
    tracker.addListener(update);
    ref.onDispose(() => tracker.removeListener(update));
    return tracker.mouseIsConnected;
  }
}
