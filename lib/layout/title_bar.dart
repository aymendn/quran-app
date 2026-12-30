import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The title bar of a Mac window, which the app draws itself. The system only
/// puts the three window buttons over it, and moves the window when it is
/// dragged.
///
/// Null on other systems, and in full screen, where there is none.
class TitleBar extends InheritedWidget {
  const TitleBar._({required this.insets, required super.child});

  static const _channel = MethodChannel('quran_app/title_bar');

  /// The height at the top, and the room of the window buttons at one side.
  final EdgeInsets insets;

  double get left => insets.left;
  double get right => insets.right;

  void zoom() => _channel.invokeMethod<void>('zoom');

  static TitleBar? of(BuildContext context) {
    final titleBar = context.dependOnInheritedWidgetOfExactType<TitleBar>();
    return titleBar == null || titleBar.insets.top == 0 ? null : titleBar;
  }

  @override
  bool updateShouldNotify(TitleBar old) => old.insets != insets;
}

/// Tells the app about the [TitleBar]. Screens that know nothing about it stay
/// below, as if it were a status bar.
class TitleBarHost extends StatefulWidget {
  const TitleBarHost({super.key, required this.child});

  final Widget child;

  @override
  State<TitleBarHost> createState() => _TitleBarHostState();
}

class _TitleBarHostState extends State<TitleBarHost> {
  EdgeInsets _insets = EdgeInsets.zero;

  @override
  void initState() {
    super.initState();
    if (defaultTargetPlatform != TargetPlatform.macOS) return;
    TitleBar._channel.setMethodCallHandler((call) async {
      if (call.method == 'insets') _setInsets(call.arguments);
    });
    _load();
  }

  Future<void> _load() async {
    try {
      _setInsets(await TitleBar._channel.invokeMethod<Object>('insets'));
    } on MissingPluginException {
      // The window has its own title bar
    }
  }

  void _setInsets(Object? value) {
    if (!mounted || value is! Map) return;
    double inset(String side) => (value[side] as num?)?.toDouble() ?? 0;
    setState(() {
      _insets = EdgeInsets.only(
        top: inset('top'),
        left: inset('left'),
        right: inset('right'),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final top = EdgeInsets.only(top: _insets.top);
    return TitleBar._(
      insets: _insets,
      child: MediaQuery(
        data: media.copyWith(
          padding: media.padding + top,
          viewPadding: media.viewPadding + top,
        ),
        child: widget.child,
      ),
    );
  }
}
