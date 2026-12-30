import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/features/downloads/download.dart';
import 'package:quran_app/features/library/legacy_content.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/utils/helper_functions.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PrefsEnum {
  theme,

  /// Replaced by [theme]
  isDarkMode,
  warmth,
  isBrightnessAuto,
  brightness,
  accent,
  pageFit,
  memorizeUnit,
  panel,
  pageNumber,
  bookmark,
  locale,
  riwayah,
  installed,
  resumeOnLaunch,
  catalog,
  recentSearches,
  isThemeAuto,
  lightTheme,
  darkTheme,
  wirdDays,
  wirdPages,

  /// Replaced by [installed]
  tafsirList,
}

final sharedPreferencesProvider = Provider<SharedPreferencesService>((ref) {
  return SharedPreferencesService();
});

class SharedPreferencesService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    // init locale
    final locale = _prefs.getString(PrefsEnum.locale.name) ?? 'ar';
    LocaleSettings.setLocaleRaw(locale);

    await _migrateDownloads();
  }

  // THEME
  String getTheme() {
    final isDark = _prefs.getBool(PrefsEnum.isDarkMode.name) ?? false;
    return _prefs.getString(PrefsEnum.theme.name) ?? (isDark ? 'dark' : 'light');
  }

  void setTheme(String value) {
    _prefs.setString(PrefsEnum.theme.name, value);
  }

  bool isThemeAuto() => _prefs.getBool(PrefsEnum.isThemeAuto.name) ?? false;

  void setThemeAuto(bool value) {
    _prefs.setBool(PrefsEnum.isThemeAuto.name, value);
  }

  /// The theme for when the device is dark, or light.
  String? getThemeFor({required bool isDark}) => _prefs.getString(
        (isDark ? PrefsEnum.darkTheme : PrefsEnum.lightTheme).name,
      );

  void setThemeFor(String value, {required bool isDark}) {
    _prefs.setString(
      (isDark ? PrefsEnum.darkTheme : PrefsEnum.lightTheme).name,
      value,
    );
  }

  double? getWarmth() => _prefs.getDouble(PrefsEnum.warmth.name);

  void setWarmth(double value) {
    _prefs.setDouble(PrefsEnum.warmth.name, value);
  }

  // BRIGHTNESS
  bool isBrightnessAuto() =>
      _prefs.getBool(PrefsEnum.isBrightnessAuto.name) ?? true;

  // ignore: avoid_positional_boolean_parameters
  void setBrightnessAuto(bool value) {
    _prefs.setBool(PrefsEnum.isBrightnessAuto.name, value);
  }

  double? getBrightness() => _prefs.getDouble(PrefsEnum.brightness.name);

  void setBrightness(double value) {
    _prefs.setDouble(PrefsEnum.brightness.name, value);
  }

  // ACCENT COLOR
  String? getAccent() => _prefs.getString(PrefsEnum.accent.name);

  void setAccent(String value) {
    _prefs.setString(PrefsEnum.accent.name, value);
  }

  // LAYOUT
  String? getPageFit() => _prefs.getString(PrefsEnum.pageFit.name);

  void setPageFit(String value) {
    _prefs.setString(PrefsEnum.pageFit.name, value);
  }

  String? getPanel() => _prefs.getString(PrefsEnum.panel.name);

  void setPanel(String? value) {
    if (value == null) {
      _prefs.remove(PrefsEnum.panel.name);
      return;
    }
    _prefs.setString(PrefsEnum.panel.name, value);
  }

  // MEMORIZATION
  String? getMemorizeUnit() => _prefs.getString(PrefsEnum.memorizeUnit.name);

  void setMemorizeUnit(String value) {
    _prefs.setString(PrefsEnum.memorizeUnit.name, value);
  }

  // PAGE NUMBER
  int getPageNumber() {
    return _prefs.getInt(PrefsEnum.pageNumber.name) ?? 1;
  }

  void setPageNumber(int value) {
    _prefs.setInt(PrefsEnum.pageNumber.name, value);
  }

  // BOOKMARK
  int? getBookmark() {
    return _prefs.getInt(PrefsEnum.bookmark.name);
  }

  void setBookmark(int? value) {
    if (value == null) {
      _prefs.remove(PrefsEnum.bookmark.name);
      return;
    }
    _prefs.setInt(PrefsEnum.bookmark.name, value);
  }

  // RECENT SEARCHES
  List<String> getRecentSearches() {
    return _prefs.getStringList(PrefsEnum.recentSearches.name) ?? [];
  }

  void setRecentSearches(List<String> value) {
    _prefs.setStringList(PrefsEnum.recentSearches.name, value);
  }

  // WIRD
  int? getWirdDays() => _prefs.getInt(PrefsEnum.wirdDays.name);

  void setWirdDays(int? value) {
    if (value == null) {
      _prefs.remove(PrefsEnum.wirdDays.name);
      return;
    }
    _prefs.setInt(PrefsEnum.wirdDays.name, value);
  }

  /// The pages read on [day]. Only the last day is kept.
  Set<int> getWirdPages(String day) {
    final saved = _prefs.getStringList(PrefsEnum.wirdPages.name) ?? [];
    if (saved.firstOrNull != day) return {};
    return saved.skip(1).map(int.parse).toSet();
  }

  void setWirdPages(String day, Set<int> pages) {
    _prefs.setStringList(PrefsEnum.wirdPages.name, [
      day,
      for (final page in pages) '$page',
    ]);
  }

  // LOCALE
  String getLocale() {
    return _prefs.getString(PrefsEnum.locale.name) ?? 'ar';
  }

  void setLocale(String value) {
    LocaleSettings.setLocaleRaw(value);
    _prefs.setString(PrefsEnum.locale.name, value);
  }

  // RIWAYAH
  static String? getRiwayah() {
    return _prefs.getString(PrefsEnum.riwayah.name);
  }

  static void setRiwayah(String? value) {
    if (value == null) {
      _prefs.remove(PrefsEnum.riwayah.name);
      return;
    }
    _prefs.setString(PrefsEnum.riwayah.name, value);
  }

  // CATALOG
  static String? getCatalog() => _prefs.getString(PrefsEnum.catalog.name);

  static Future<void> setCatalog(String value) {
    return _prefs.setString(PrefsEnum.catalog.name, value);
  }

  // INSTALLED CONTENT
  static List<Download> getInstalled() {
    final jsonList = _prefs.getStringList(PrefsEnum.installed.name) ?? [];
    return jsonList.map(Download.decode).toList();
  }

  static Future<void> setInstalled(List<Download> value) {
    return _prefs.setStringList(
      PrefsEnum.installed.name,
      value.map((e) => e.encode()).toList(),
    );
  }

  /// Downloads paused because the app was closed.
  static List<String> getResumeOnLaunch() {
    return _prefs.getStringList(PrefsEnum.resumeOnLaunch.name) ?? [];
  }

  static Future<void> setResumeOnLaunch(List<String> ids) {
    return _prefs.setStringList(PrefsEnum.resumeOnLaunch.name, ids);
  }

  /// Registers what was downloaded before the app kept track of it.
  static Future<void> _migrateDownloads() async {
    if (_prefs.containsKey(PrefsEnum.installed.name)) return;

    final tafsirs = _prefs.getStringList(PrefsEnum.tafsirList.name) ?? [];
    final items = [
      ?LegacyContent.riwayah(getRiwayah()),
      for (final tafsir in tafsirs)
        ?LegacyContent.tafsir(HelperFunctions.jsonDecodeSafe(tafsir)),
    ];
    await setInstalled([for (final item in items) item.toDownload()]);
    await _prefs.remove(PrefsEnum.tafsirList.name);
  }
}
