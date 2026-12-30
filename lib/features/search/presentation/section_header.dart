import 'package:flutter/material.dart';
import 'package:quran_app/extensions/context_extensions.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.count, this.trailing});

  final String title;
  final int? count;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.colors.surface,
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                text: title,
                children: [
                  if (count != null)
                    TextSpan(
                      text: '  $count',
                      style: TextStyle(
                        color: context.colors.label,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
              style: context.textTheme.titleSmall,
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
