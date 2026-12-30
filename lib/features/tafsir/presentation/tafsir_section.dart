import 'package:flutter/material.dart';
import 'package:quran_app/features/home/data/quran_local_data_source.dart';
import 'package:quran_app/features/tafsir/presentation/single_tafsir_section.dart';
import 'package:quran_app/features/tafsir/presentation/tafsir_empty_section.dart';

class TafsirSection extends StatelessWidget {
  const TafsirSection({super.key, required this.tafsirs});

  final List<TafsirText> tafsirs;

  @override
  Widget build(BuildContext context) {
    if (tafsirs.isEmpty) return const TafsirEmptySection();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (:tafsir, :text) in tafsirs)
          SingleTafsirSection(tafsir, text),
      ],
    );
  }
}
