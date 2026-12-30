import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/layout/input.dart';
import 'package:quran_app/layout/window_layout.dart';

/// Where the controls of the reading screen are.
enum HomeControls {
  /// Dark bars over the page, opened with a tap. For phones.
  bars,

  /// A toolbar that slides over the page with a tap. For touch tablets.
  slidingToolbar,

  /// A toolbar that stays above the page. For a mouse.
  toolbar;

  factory HomeControls.of(BuildContext context, WidgetRef ref) {
    if (isDesktop) return toolbar;
    final layout = WindowLayout.of(context);
    if (!layout.isLarge) return bars;
    return ref.watch(hasMouseProvider) ? toolbar : slidingToolbar;
  }
}
