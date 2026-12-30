import 'package:flutter/material.dart';

extension ScreenUtilsExt on num {
  SizedBox get gapH => SizedBox(height: toDouble());

  SizedBox get gapW => SizedBox(width: toDouble());

  BorderRadius get borderRadius => BorderRadius.circular(toDouble());

  Radius get radius => Radius.circular(toDouble());

  EdgeInsets get paddingAll => EdgeInsets.all(toDouble());
}
