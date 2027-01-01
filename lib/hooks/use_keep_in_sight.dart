import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

/// Scrolls to the current row when it changes, if it is out of sight. The list
/// may stay open beside the page while the pages are turned.
void useKeepInSight(
  ScrollController controller, {
  required int row,
  required double offset,
  required double extent,
}) {
  final last = useRef(row);
  useEffect(() {
    if (last.value == row) return null;
    last.value = row;
    if (!controller.hasClients) return null;

    final position = controller.position;
    final isInSight = offset >= position.pixels &&
        offset + extent <= position.pixels + position.viewportDimension;
    if (isInSight) return null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!controller.hasClients) return;
      controller.animateTo(
        min(max(0, offset - 2 * extent), controller.position.maxScrollExtent),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    });
    return null;
  }, [row]);
}
