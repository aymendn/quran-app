import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:quran_app/extensions/context_extensions.dart';
import 'package:quran_app/i18n/strings.g.dart';

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final VoidCallback onClear;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    );

    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      // keeps the keyboard when there is nothing to open
      onEditingComplete: onSubmitted,
      style: context.textTheme.bodyMedium,
      cursorColor: context.colors.textPrimary,
      decoration: InputDecoration(
        hintText: context.t.searchHint,
        hintStyle: context.textFieldHintStyle,
        hintMaxLines: 1,
        filled: true,
        fillColor: context.colors.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: context.colors.strokeDarker),
        ),
        prefixIcon: Icon(Symbols.search_rounded, color: context.colors.label),
        suffixIcon: ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  onPressed: onClear,
                  tooltip: context.t.clear,
                  icon: const Icon(Symbols.close_rounded, size: 20),
                ),
        ),
      ),
    );
  }
}
