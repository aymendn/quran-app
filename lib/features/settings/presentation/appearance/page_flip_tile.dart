import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/features/home/presentation/reader/page_flip.dart';
import 'package:quran_app/i18n/strings.g.dart';

class PageFlipTile extends ConsumerWidget {
  const PageFlipTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SwitchListTile(
      secondary: const Icon(Symbols.auto_stories),
      title: Text(context.t.pageFlip),
      value: isPageFlipOn(context, ref),
      onChanged: ref.read(pageFlipProvider.notifier).set,
    );
  }
}
