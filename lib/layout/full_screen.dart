import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/layout/input.dart';
import 'package:window_manager/window_manager.dart';

/// Whether the window fills the screen of a computer. Always false elsewhere.
final fullScreenProvider =
    NotifierProvider<FullScreen, bool>(FullScreen.new);

class FullScreen extends Notifier<bool> with WindowListener {
  @override
  bool build() {
    if (!isDesktop) return false;
    ref.onDispose(() => windowManager.removeListener(this));
    unawaited(_start());
    return false;
  }

  Future<void> _start() async {
    try {
      await windowManager.ensureInitialized();
      // The system can change it too, with the menu or a window button
      windowManager.addListener(this);
      if (defaultTargetPlatform == TargetPlatform.windows) {
        // The plugin replaces the one set in windows/runner/win32_window.cpp
        await windowManager.setMinimumSize(const Size(360, 520));
      }
      _set(await windowManager.isFullScreen());
    } on MissingPluginException {
      // In tests
    }
  }

  void _set(bool value) {
    if (ref.mounted) state = value;
  }

  Future<void> toggle() async {
    if (!isDesktop) return;
    final value = !state;
    try {
      await windowManager.setFullScreen(value);
      _set(value);
    } on MissingPluginException {
      // In tests
    }
  }

  @override
  void onWindowEnterFullScreen() => _set(true);

  @override
  void onWindowLeaveFullScreen() => _set(false);
}
