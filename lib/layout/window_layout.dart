import 'package:flutter/widgets.dart';

/// How much room the app has. It depends on the window, not on the kind of
/// device. What depends on having a mouse is in `input.dart`.
///
/// Only the screens ask for it, to arrange their parts. The parts themselves
/// adapt to the constraints they get.
enum WindowLayout {
  /// A phone.
  compact,

  /// A phone on its side: wide, but with little height.
  short,

  /// An upright tablet.
  medium,

  /// A tablet on its side, or a computer.
  wide;

  static const _mediumWidth = 600.0;
  static const _wideWidth = 1000.0;
  static const _shortHeight = 480.0;

  factory WindowLayout.of(BuildContext context) =>
      WindowLayout.fromSize(MediaQuery.sizeOf(context));

  factory WindowLayout.fromSize(Size size) {
    if (size.height < _shortHeight && size.width > size.height) return short;
    if (size.width < _mediumWidth) return compact;
    if (size.width < _wideWidth) return medium;
    return wide;
  }

  bool get isCompact => this == compact;
  bool get isShort => this == short;

  /// A tablet or a computer.
  bool get isLarge => this == medium || this == wide;

  /// Whether a panel can stay open beside the page.
  bool get canDock => this == wide;
}
