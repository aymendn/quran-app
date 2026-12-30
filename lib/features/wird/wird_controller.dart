import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_app/features/library/library_providers.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';

/// The pages to read each day to finish the Quran in time.
class WirdState {
  const WirdState({this.days, this.pageCount = 604, this.read = const {}});

  /// To finish the Quran in. Null if there is no goal.
  final int? days;
  final int pageCount;

  /// The pages read today.
  final Set<int> read;

  static int pagesADay(int pageCount, int days) => (pageCount / days).ceil();

  int get goal => days == null ? 0 : pagesADay(pageCount, days!);
  bool get isDone => days != null && read.length >= goal;

  /// From 0 to 1.
  double get progress =>
      days == null ? 0 : (read.length / goal).clamp(0, 1).toDouble();
}

/// For tests.
final todayProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final wirdProvider =
    NotifierProvider<WirdController, WirdState>(WirdController.new);

class WirdController extends Notifier<WirdState> {
  SharedPreferencesService get _prefs => ref.read(sharedPreferencesProvider);

  String get _today {
    final now = ref.read(todayProvider)();
    return '${now.year}-${now.month}-${now.day}';
  }

  @override
  WirdState build() => WirdState(
        days: _prefs.getWirdDays(),
        pageCount: ref.watch(
              activeRiwayahProvider.select((riwayah) => riwayah?.pageCount),
            ) ??
            604,
        read: _prefs.getWirdPages(_today),
      );

  void setDays(int? days) {
    _prefs.setWirdDays(days);
    state = WirdState(days: days, pageCount: state.pageCount, read: state.read);
  }

  void addRead(List<int> pages) => _set({..._prefs.getWirdPages(_today), ...pages});

  /// Starts over if it is another day.
  void refresh() => _set(_prefs.getWirdPages(_today));

  void _set(Set<int> read) {
    if (read.length == state.read.length && read.containsAll(state.read)) {
      return;
    }
    _prefs.setWirdPages(_today, read);
    state = WirdState(days: state.days, pageCount: state.pageCount, read: read);
  }
}
