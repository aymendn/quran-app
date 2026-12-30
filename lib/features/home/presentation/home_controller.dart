import 'package:carousel_slider_plus/carousel_controller.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';

final homeControllerProvider =
    NotifierProvider<HomeController, HomeState>(HomeController.new);

final currentPageProvider = Provider<int>((ref) {
  return ref.watch(homeControllerProvider).currentPage;
});

class HomeController extends Notifier<HomeState> {
  final carouselController = CarouselSliderController();

  @override
  HomeState build() => HomeState(currentPage: prefs.getPageNumber());

  SharedPreferencesService get prefs => ref.read(sharedPreferencesProvider);

  void toggleMenu() {
    state = state.toggleMenu();
  }

  void goToPage(int page) {
    carouselController.jumpToPage(page - 1);
    state = state.setCurrentPageWithJump(page);
    updatePageInPrefs();
  }

  void setCurrentPage(int page) {
    state = state.setCurrentPage(page);
    updatePageInPrefs();
  }

  void updatePageInPrefs() {
    prefs.setPageNumber(state.currentPage);
  }
}

class HomeState extends Equatable {
  const HomeState({
    this.currentPage = 1,
    this.isShowMenu = false,
  });

  final int currentPage;
  final bool isShowMenu;

  HomeState copyWith({
    int? currentPage,
    bool? isShowMenu,
  }) {
    return HomeState(
      currentPage: currentPage ?? this.currentPage,
      isShowMenu: isShowMenu ?? this.isShowMenu,
    );
  }

  HomeState setCurrentPage(int currentPage) {
    return copyWith(currentPage: currentPage);
  }

  HomeState setCurrentPageWithJump(int currentPage) {
    return copyWith(
      currentPage: currentPage,
      isShowMenu: false,
    );
  }

  HomeState toggleMenu() {
    return copyWith(isShowMenu: !isShowMenu);
  }

  @override
  List<Object?> get props => [currentPage, isShowMenu];
}
