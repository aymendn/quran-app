import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quran_app/assets/fonts.gen.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/home/domain/verse_model.dart';

class VerseWidget extends StatelessWidget {
  const VerseWidget({super.key, required this.verse});

  final Verse verse;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: verse.text,
              style: TextStyle(
                fontSize: 24.spMin,
                fontFamily: FontFamily.uthmanicHafs,
              ),
            ),
            TextSpan(
              text: ' \uFD3F${verse.ayah}\uFD3E',
              style: TextStyle(
                fontSize: 20.spMin,
                fontFamily: FontFamily.uthmanTN,
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
