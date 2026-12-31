import 'package:flutter/material.dart';
import 'package:quran_app/assets/fonts.gen.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/features/library/content_item.dart';

class SingleTafsirSection extends StatelessWidget {
  const SingleTafsirSection(this.tafsir, this.text, {super.key});

  final ContentItem tafsir;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            tafsir.name.displayText(context),
            style: context.textTheme.labelMedium,
          ),
        ),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          margin: EdgeInsets.only(bottom: 18, top: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: context.colors.surfaceContainer,
            border: Border.all(
              color: context.colorScheme.onSurface.withValues(alpha: .1),
              width: 1,
            ),
          ),
          child: Text(
            text,
            // Always in Arabic, whatever the language of the app
            textDirection: TextDirection.rtl,
            style: context.textTheme.bodyMedium?.copyWith(
              height: 1.5,
              fontSize: 18,
              fontFamily: FontFamily.uthmanTN,
            ),
          ),
        ),
      ],
    );
  }
}
