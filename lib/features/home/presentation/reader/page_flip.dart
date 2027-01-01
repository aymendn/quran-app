import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/layout/input.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';

/// Whether pages turn like paper. Null until the user chooses.
final pageFlipProvider =
    NotifierProvider<PageFlipSetting, bool?>(PageFlipSetting.new);

class PageFlipSetting extends Notifier<bool?> {
  @override
  bool? build() => ref.read(sharedPreferencesProvider).getPageFlip();

  // ignore: avoid_positional_boolean_parameters
  void set(bool value) {
    state = value;
    ref.read(sharedPreferencesProvider).setPageFlip(value);
  }
}

/// What the user chose. Otherwise it is on for computers and tablets, and off
/// for phones, however they are held.
bool isPageFlipOn(BuildContext context, WidgetRef ref) =>
    ref.watch(pageFlipProvider) ??
    (isDesktop || MediaQuery.sizeOf(context).shortestSide >= 600);
