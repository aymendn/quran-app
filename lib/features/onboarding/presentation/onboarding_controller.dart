import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/features/downloads/download_manager.dart';
import 'package:quran_app/features/library/content_item.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/router/app_router.dart';
import 'package:quran_app/router/routes.dart';

/// The riwayah picked during onboarding. It is saved, so an unfinished
/// download shows up again after the app is reopened.
final onboardingControllerProvider =
    NotifierProvider<OnboardingController, String?>(OnboardingController.new);

class OnboardingController extends Notifier<String?> {
  @override
  String? build() => ref.read(chosenRiwayahProvider);

  void select(String id) => state = id;

  Future<void> download(ContentItem riwayah) async {
    state = riwayah.id;
    ref.read(chosenRiwayahProvider.notifier).choose(riwayah.id);
    ref.read(goRouterProvider).goNamed(Routes.download.name);
    await ref.read(downloadsProvider.notifier).start(riwayah.toDownload());
  }
}
