import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_app/features/downloads/download.dart';
import 'package:quran_app/features/downloads/download_manager.dart';
import 'package:quran_app/features/home/presentation/home_screen.dart';
import 'package:quran_app/features/index/presentation/index_screen.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/features/onboarding/presentation/choose_riwayah/choose_riwayah_screen.dart';
import 'package:quran_app/features/onboarding/presentation/downlaod/download_screen.dart';
import 'package:quran_app/features/onboarding/presentation/onboarding/onboarding_screen.dart';
import 'package:quran_app/features/settings/presentation/manage_riwayah/manage_riwayah_screen.dart';
import 'package:quran_app/features/settings/presentation/manage_tafsir/manage_tafsir_screen.dart';
import 'package:quran_app/features/settings/presentation/settings_screen.dart';
import 'package:quran_app/router/custom_go_route.dart';
import 'package:quran_app/router/route_utils.dart';
import 'package:quran_app/router/routes.dart';

final currentRouteProvider = Provider<String>((ref) {
  final routeInformation = ref.watch(goRouterProvider).routeInformationProvider;

  // recompute whenever the router reports a new location
  routeInformation.addListener(ref.invalidateSelf);
  ref.onDispose(() => routeInformation.removeListener(ref.invalidateSelf));

  return routeInformation.value.uri.pathSegments.first;
});

final goRouterProvider = Provider<GoRouter>((ref) {
  final routerNotifier = RouterNotifier(ref);

  return GoRouter(
    initialLocation: _initialLocation(ref),
    refreshListenable: routerNotifier,
    routes: routerNotifier.routes,
    redirect: routerNotifier.redirect,
  );
});

/// Reads if there is something to read, and otherwise goes back to the riwayah
/// being downloaded when the app was closed.
String _initialLocation(Ref ref) {
  if (ref.read(activeRiwayahProvider) != null) return '/home';

  final id = ref.read(chosenRiwayahProvider);
  final status = ref.read(downloadProvider(id ?? '')).status;
  return status == DownloadStatus.none ? '/onboarding' : '/download';
}

class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this.ref) {
    init();
  }
  final Ref ref;
  bool get isLogged {
    return false;
    // return ref.read(tokenControllerProvider) != null;
  }

  void init() {
    // ref.listen(initialRouteProvider, (_, _) {
    //   notifyListeners();
    // });
  }

  FutureOr<String?> redirect(BuildContext context, GoRouterState state) async {
    return RouteUtils.redirect(state: state, ref: ref);
  }

  final List<RouteBase> routes = [
    // home
    CustomGoRoute(
      path: '/home',
      name: Routes.home.name,
      page: const HomeScreen(),
      routes: [
        CustomGoRoute(
          path: 'settings',
          name: Routes.settings.name,
          page: const SettingsScreen(),
          isCard: true,
          routes: [
            CustomGoRoute(
              path: 'manage-riwayah',
              name: Routes.manageRiwayah.name,
              page: const ManageRiwayahScreen(),
              isCard: true,
            ),
            CustomGoRoute(
              path: 'manage-tafsir',
              name: Routes.manageTafsir.name,
              page: const ManageTafsirScreen(),
              isCard: true,
            ),
          ],
        ),
        CustomGoRoute(
          path: 'index',
          name: Routes.index_.name,
          page: const IndexScreen(),
        ),
        CustomGoRoute(
          path: 'search',
          name: Routes.search.name,
          page: const IndexScreen(autofocus: true),
        ),
        CustomGoRoute(
          path: 'tafsir',
          name: Routes.tafsir.name,
          page: const IndexScreen(),
        ),
      ],
    ),

    // onboarding
    CustomGoRoute(
      path: '/onboarding',
      name: Routes.onboarding.name,
      page: const OnboardingScreen(),
      routes: [
        // choose riwayah
        CustomGoRoute(
          path: 'choose-riwayah',
          name: Routes.chooseRiwayah.name,
          page: const ChooseRiwayahScreen(),
        ),
      ],
    ),

    // download
    CustomGoRoute(
      path: '/download',
      name: Routes.download.name,
      page: const DownloadScreen(),
    ),
  ];
}
