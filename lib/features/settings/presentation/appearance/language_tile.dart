import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/common_widgets/options_sheet.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';

class LanguageTile extends StatelessWidget {
  const LanguageTile({super.key, this.contentPadding, this.shape});

  final EdgeInsetsGeometry? contentPadding;
  final ShapeBorder? shape;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Symbols.language),
      onTap: () => showOptionsSheet(context, const _LanguageSheet()),
      title: Text(context.t.language),
      subtitle: Text(context.t.languageOtherLanguage),
      trailing: Text(context.languageAsText),
      contentPadding: contentPadding,
      shape: shape,
    );
  }
}

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OptionsSheet<AppLocale>(
      title: context.t.language,
      selected: TranslationProvider.of(context).locale,
      onSelected: (locale) =>
          ref.read(sharedPreferencesProvider).setLocale(locale.languageCode),
      // In their own language, so people always find theirs
      options: const [
        SheetOption(value: AppLocale.ar, title: 'العربية', subtitle: 'Arabic'),
        SheetOption(value: AppLocale.en, title: 'English', subtitle: 'الإنجليزية'),
      ],
    );
  }
}
