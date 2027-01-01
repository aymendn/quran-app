///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsEn extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEn({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsEn _root = this; // ignore: unused_field

	@override 
	TranslationsEn $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEn(meta: meta ?? this.$meta);

	// Translations
	@override String get languageCode => 'en';
	@override String get appName => 'Quran';
	@override String get next => 'Next';
	@override String get medinan => 'Medinan';
	@override String get meccan => 'Meccan';
	@override String get tafsir => 'Tafsir';
	@override String get manageRiwayah => 'Manage Riwayahs';
	@override String get manageRiwayahHint => 'To delete the one you are reading, switch to another first.';
	@override String get readingNow => 'Reading now';
	@override String get tapToRead => 'Tap to read';
	@override String get manageTafsir => 'Manage Tafsirs';
	@override String get noTafsir => 'No Tafsirs downloaded yet, please add a tafsir from the tafsir page.';
	@override String get chooseRiwayah => 'Choose Riwayah';
	@override String get highQuality => 'High Quality';
	@override String get lowQuality => 'Low Quality';
	@override String get confirmDelete => 'Confirm Delete';
	@override String get confirmDeleteMessage => 'Are you sure you want to delete this item?';
	@override String get downloading => 'Downloading';
	@override String get downloadingErrorMessage => 'An error occurred while downloading';
	@override String get pause => 'Pause';
	@override String get resume => 'Resume';
	@override String get downloadQueued => 'Waiting';
	@override String get downloadRetrying => 'Connection lost, retrying';
	@override String get downloadPaused => 'Paused';
	@override String get downloadInstalling => 'Preparing';
	@override String get downloadFinished => 'Download finished';
	@override late final _Translations$downloadErrors$en downloadErrors = _Translations$downloadErrors$en._(_root);
	@override String get index => 'Index';
	@override String get sidebar => 'Sidebar';
	@override String get bookmark => 'Bookmark';
	@override String get saved => 'Saved';
	@override String get savedHere => 'Saved Here';
	@override String version({required Object version}) => 'Version ${version}';
	@override String get settings => 'Settings';
	@override String get themeMode => 'Theme Mode';
	@override String get light => 'Light';
	@override String get sepia => 'Sepia';
	@override String get darkSepiaPages => 'Dark, Sepia Pages';
	@override String get darkWhitePages => 'Dark, White Pages';
	@override String get softDark => 'Soft Dark';
	@override String get dark => 'Dark';
	@override String get warmth => 'Warmth';
	@override String get brightness => 'Brightness';
	@override String get auto => 'Auto';
	@override String get custom => 'Custom';
	@override String get color => 'Color';
	@override late final _Translations$colors$en colors = _Translations$colors$en._(_root);
	@override String get language => 'Language';
	@override String get languageOtherLanguage => 'اللغة';
	@override String get arabic => 'Arabic';
	@override String get english => 'English';
	@override String get downloadRequired => 'Download Required';
	@override String get fileDownloadMessage => 'Some files need to be downloaded before using this app.';
	@override String get download => 'Download';
	@override String get fileSize => 'File Size';
	@override String get cancel => 'Cancel';
	@override String get chapter => 'Chapter';
	@override String get chapters => 'Surahs';
	@override String get searchHint => 'Surah, ayah, page or word';
	@override String get recentSearches => 'Recent';
	@override String get clear => 'Clear';
	@override String get searchExamples => 'Try';
	@override String get goTo => 'Go to';
	@override String get all => 'All';
	@override String showAllSurahs({required Object n}) => 'Show all ${n} surahs';
	@override String get noResults => 'Nothing found';
	@override String get noResultsHint => 'Try fewer words, or a surah name with an ayah number, like Al-Kahf 10.';
	@override String missingAyah({required Object surah, required Object n}) => '${surah} has ${n} ayahs';
	@override String get juzAndQuarters => 'Juz';
	@override String pageNumber({required Object n}) => 'Page ${n}';
	@override String juzNumber({required Object n}) => 'Juz ${n}';
	@override String hizbNumber({required Object n}) => 'Hizb ${n}';
	@override String surahNumber({required Object n}) => 'Surah ${n}';
	@override String ayahNumber({required Object n}) => 'Ayah ${n}';
	@override String surahAyah({required Object surah, required Object n}) => '${surah}, ayah ${n}';
	@override late final _Translations$quarterOfHizb$en quarterOfHizb = _Translations$quarterOfHizb$en._(_root);
	@override String backToPage({required Object n}) => 'Back to page ${n}';
	@override String get search => 'Search';
	@override String get page => 'Page';
	@override String get juz => 'Juz';
	@override String get hizb => 'Hizb';
	@override String fromTo({required Object from, required Object to}) => '${from}–${to}';
	@override String bookmarkMoved({required Object n}) => 'Moved from page ${n}';
	@override String get undo => 'Undo';
	@override String get nextPage => 'Next page';
	@override String get previousPage => 'Previous page';
	@override String get fitPages => 'Whole pages';
	@override String get fitWidth => 'Larger page';
	@override String get pageFlip => 'Page flip animation';
	@override late final _Translations$memorize$en memorize = _Translations$memorize$en._(_root);
	@override String get copyAyah => 'Copy ayah';
	@override String get shareAyah => 'Share ayah';
	@override String get copyPageNumber => 'Copy page number';
	@override String get copied => 'Copied';
	@override String get removeBookmark => 'Remove bookmark';
	@override String get fullScreen => 'Full screen';
	@override String get exitFullScreen => 'Exit full screen';
	@override late final _Translations$shortcuts$en shortcuts = _Translations$shortcuts$en._(_root);
	@override late final _Translations$wird$en wird = _Translations$wird$en._(_root);
	@override late final _Translations$autoTheme$en autoTheme = _Translations$autoTheme$en._(_root);
	@override String get youAreHere => 'You\'re here';
	@override String get goToThisPage => 'Go to page';
	@override String get surah => 'Surah';
	@override String get ayah => 'Ayah';
	@override String get verse => 'Verse';
	@override String get verses => 'Ayahs';
	@override String verseCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 ayah',
		other: '${n} ayahs',
	);
	@override String get word => 'Word';
	@override String get retry => 'Retry';
	@override String get downloadWaitingMessage => 'Invest waiting minutes in Dhikr and Istighfar';
	@override late final _Translations$exceptions$en exceptions = _Translations$exceptions$en._(_root);
}

// Path: downloadErrors
class _Translations$downloadErrors$en extends Translations$downloadErrors$ar {
	_Translations$downloadErrors$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get network => 'The internet connection was lost';
	@override String get server => 'The file is not available right now';
	@override String get storage => 'Not enough space on the device';
	@override String get corrupted => 'The downloaded file is damaged';
}

// Path: colors
class _Translations$colors$en extends Translations$colors$ar {
	_Translations$colors$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get emerald => 'Emerald';
	@override String get emeraldHint => 'The default';
	@override String get blue => 'Blue';
	@override String get orange => 'Orange';
	@override String get monochrome => 'Monochrome';
	@override String get adaptive => 'Adaptive';
	@override String get adaptiveHint => 'Follows the color of your device';
}

// Path: quarterOfHizb
class _Translations$quarterOfHizb$en extends Translations$quarterOfHizb$ar {
	_Translations$quarterOfHizb$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String first({required Object n}) => 'Hizb ${n}';
	@override String second({required Object n}) => '¼ of hizb ${n}';
	@override String third({required Object n}) => '½ of hizb ${n}';
	@override String fourth({required Object n}) => '¾ of hizb ${n}';
}

// Path: memorize
class _Translations$memorize$en extends Translations$memorize$ar {
	_Translations$memorize$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Memorize';
	@override String get byVerse => 'Ayah';
	@override String get byLine => 'Line';
	@override String get verseHint => 'Tap for the next ayah, hold to pick one';
	@override String get lineHint => 'Tap for the next line, hold to pick one';
	@override String get hideLast => 'Hide the last one';
	@override String get showAll => 'Show the page';
	@override String get hideAll => 'Hide the page';
	@override String get stop => 'Stop memorizing';
}

// Path: shortcuts
class _Translations$shortcuts$en extends Translations$shortcuts$ar {
	_Translations$shortcuts$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Keyboard shortcuts';
	@override String get space => 'Space';
	@override String get down => 'Down the page, then the next';
	@override String get up => 'Up the page, then the previous';
	@override String get close => 'Close, or exit full screen';
	@override String get startStop => 'Start or stop';
	@override String get showNext => 'Show the next one';
}

// Path: wird
class _Translations$wird$en extends Translations$wird$ar {
	_Translations$wird$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Daily wird';
	@override String get off => 'Off';
	@override String finishIn({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Finish in 1 day',
		other: 'Finish in ${n} days',
	);
	@override String pagesADay({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 page a day',
		other: '${n} pages a day',
	);
	@override String progress({required Object n, required Object goal}) => 'Today: ${n} of ${goal} pages';
	@override String get done => 'Today\'s wird is done';
}

// Path: autoTheme
class _Translations$autoTheme$en extends Translations$autoTheme$ar {
	_Translations$autoTheme$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Follow the device';
	@override String get light => 'You are choosing for light mode';
	@override String get dark => 'You are choosing for dark mode';
}

// Path: exceptions
class _Translations$exceptions$en extends Translations$exceptions$ar {
	_Translations$exceptions$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$exceptions$network$en network = _Translations$exceptions$network$en._(_root);
	@override late final _Translations$exceptions$timeout$en timeout = _Translations$exceptions$timeout$en._(_root);
	@override late final _Translations$exceptions$server$en server = _Translations$exceptions$server$en._(_root);
	@override late final _Translations$exceptions$unknown$en unknown = _Translations$exceptions$unknown$en._(_root);
	@override late final _Translations$exceptions$custom$en custom = _Translations$exceptions$custom$en._(_root);
}

// Path: exceptions.network
class _Translations$exceptions$network$en extends Translations$exceptions$network$ar {
	_Translations$exceptions$network$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Network Error';
	@override String get message => 'Please check your internet connection.';
}

// Path: exceptions.timeout
class _Translations$exceptions$timeout$en extends Translations$exceptions$timeout$ar {
	_Translations$exceptions$timeout$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Slow Internet';
	@override String get message => 'Please check your internet connection.';
}

// Path: exceptions.server
class _Translations$exceptions$server$en extends Translations$exceptions$server$ar {
	_Translations$exceptions$server$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Server Error';
	@override String get message => 'A server error has occurred.';
}

// Path: exceptions.unknown
class _Translations$exceptions$unknown$en extends Translations$exceptions$unknown$ar {
	_Translations$exceptions$unknown$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Unknown Error';
	@override String get message => 'An unknown error has occurred.';
}

// Path: exceptions.custom
class _Translations$exceptions$custom$en extends Translations$exceptions$custom$ar {
	_Translations$exceptions$custom$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Error';
	@override String get message => 'An error has occurred.';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEn {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'languageCode' => 'en',
			'appName' => 'Quran',
			'next' => 'Next',
			'medinan' => 'Medinan',
			'meccan' => 'Meccan',
			'tafsir' => 'Tafsir',
			'manageRiwayah' => 'Manage Riwayahs',
			'manageRiwayahHint' => 'To delete the one you are reading, switch to another first.',
			'readingNow' => 'Reading now',
			'tapToRead' => 'Tap to read',
			'manageTafsir' => 'Manage Tafsirs',
			'noTafsir' => 'No Tafsirs downloaded yet, please add a tafsir from the tafsir page.',
			'chooseRiwayah' => 'Choose Riwayah',
			'highQuality' => 'High Quality',
			'lowQuality' => 'Low Quality',
			'confirmDelete' => 'Confirm Delete',
			'confirmDeleteMessage' => 'Are you sure you want to delete this item?',
			'downloading' => 'Downloading',
			'downloadingErrorMessage' => 'An error occurred while downloading',
			'pause' => 'Pause',
			'resume' => 'Resume',
			'downloadQueued' => 'Waiting',
			'downloadRetrying' => 'Connection lost, retrying',
			'downloadPaused' => 'Paused',
			'downloadInstalling' => 'Preparing',
			'downloadFinished' => 'Download finished',
			'downloadErrors.network' => 'The internet connection was lost',
			'downloadErrors.server' => 'The file is not available right now',
			'downloadErrors.storage' => 'Not enough space on the device',
			'downloadErrors.corrupted' => 'The downloaded file is damaged',
			'index' => 'Index',
			'sidebar' => 'Sidebar',
			'bookmark' => 'Bookmark',
			'saved' => 'Saved',
			'savedHere' => 'Saved Here',
			'version' => ({required Object version}) => 'Version ${version}',
			'settings' => 'Settings',
			'themeMode' => 'Theme Mode',
			'light' => 'Light',
			'sepia' => 'Sepia',
			'darkSepiaPages' => 'Dark, Sepia Pages',
			'darkWhitePages' => 'Dark, White Pages',
			'softDark' => 'Soft Dark',
			'dark' => 'Dark',
			'warmth' => 'Warmth',
			'brightness' => 'Brightness',
			'auto' => 'Auto',
			'custom' => 'Custom',
			'color' => 'Color',
			'colors.emerald' => 'Emerald',
			'colors.emeraldHint' => 'The default',
			'colors.blue' => 'Blue',
			'colors.orange' => 'Orange',
			'colors.monochrome' => 'Monochrome',
			'colors.adaptive' => 'Adaptive',
			'colors.adaptiveHint' => 'Follows the color of your device',
			'language' => 'Language',
			'languageOtherLanguage' => 'اللغة',
			'arabic' => 'Arabic',
			'english' => 'English',
			'downloadRequired' => 'Download Required',
			'fileDownloadMessage' => 'Some files need to be downloaded before using this app.',
			'download' => 'Download',
			'fileSize' => 'File Size',
			'cancel' => 'Cancel',
			'chapter' => 'Chapter',
			'chapters' => 'Surahs',
			'searchHint' => 'Surah, ayah, page or word',
			'recentSearches' => 'Recent',
			'clear' => 'Clear',
			'searchExamples' => 'Try',
			'goTo' => 'Go to',
			'all' => 'All',
			'showAllSurahs' => ({required Object n}) => 'Show all ${n} surahs',
			'noResults' => 'Nothing found',
			'noResultsHint' => 'Try fewer words, or a surah name with an ayah number, like Al-Kahf 10.',
			'missingAyah' => ({required Object surah, required Object n}) => '${surah} has ${n} ayahs',
			'juzAndQuarters' => 'Juz',
			'pageNumber' => ({required Object n}) => 'Page ${n}',
			'juzNumber' => ({required Object n}) => 'Juz ${n}',
			'hizbNumber' => ({required Object n}) => 'Hizb ${n}',
			'surahNumber' => ({required Object n}) => 'Surah ${n}',
			'ayahNumber' => ({required Object n}) => 'Ayah ${n}',
			'surahAyah' => ({required Object surah, required Object n}) => '${surah}, ayah ${n}',
			'quarterOfHizb.first' => ({required Object n}) => 'Hizb ${n}',
			'quarterOfHizb.second' => ({required Object n}) => '¼ of hizb ${n}',
			'quarterOfHizb.third' => ({required Object n}) => '½ of hizb ${n}',
			'quarterOfHizb.fourth' => ({required Object n}) => '¾ of hizb ${n}',
			'backToPage' => ({required Object n}) => 'Back to page ${n}',
			'search' => 'Search',
			'page' => 'Page',
			'juz' => 'Juz',
			'hizb' => 'Hizb',
			'fromTo' => ({required Object from, required Object to}) => '${from}–${to}',
			'bookmarkMoved' => ({required Object n}) => 'Moved from page ${n}',
			'undo' => 'Undo',
			'nextPage' => 'Next page',
			'previousPage' => 'Previous page',
			'fitPages' => 'Whole pages',
			'fitWidth' => 'Larger page',
			'pageFlip' => 'Page flip animation',
			'memorize.title' => 'Memorize',
			'memorize.byVerse' => 'Ayah',
			'memorize.byLine' => 'Line',
			'memorize.verseHint' => 'Tap for the next ayah, hold to pick one',
			'memorize.lineHint' => 'Tap for the next line, hold to pick one',
			'memorize.hideLast' => 'Hide the last one',
			'memorize.showAll' => 'Show the page',
			'memorize.hideAll' => 'Hide the page',
			'memorize.stop' => 'Stop memorizing',
			'copyAyah' => 'Copy ayah',
			'shareAyah' => 'Share ayah',
			'copyPageNumber' => 'Copy page number',
			'copied' => 'Copied',
			'removeBookmark' => 'Remove bookmark',
			'fullScreen' => 'Full screen',
			'exitFullScreen' => 'Exit full screen',
			'shortcuts.title' => 'Keyboard shortcuts',
			'shortcuts.space' => 'Space',
			'shortcuts.down' => 'Down the page, then the next',
			'shortcuts.up' => 'Up the page, then the previous',
			'shortcuts.close' => 'Close, or exit full screen',
			'shortcuts.startStop' => 'Start or stop',
			'shortcuts.showNext' => 'Show the next one',
			'wird.title' => 'Daily wird',
			'wird.off' => 'Off',
			'wird.finishIn' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Finish in 1 day', other: 'Finish in ${n} days', ), 
			'wird.pagesADay' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 page a day', other: '${n} pages a day', ), 
			'wird.progress' => ({required Object n, required Object goal}) => 'Today: ${n} of ${goal} pages',
			'wird.done' => 'Today\'s wird is done',
			'autoTheme.title' => 'Follow the device',
			'autoTheme.light' => 'You are choosing for light mode',
			'autoTheme.dark' => 'You are choosing for dark mode',
			'youAreHere' => 'You\'re here',
			'goToThisPage' => 'Go to page',
			'surah' => 'Surah',
			'ayah' => 'Ayah',
			'verse' => 'Verse',
			'verses' => 'Ayahs',
			'verseCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 ayah', other: '${n} ayahs', ), 
			'word' => 'Word',
			'retry' => 'Retry',
			'downloadWaitingMessage' => 'Invest waiting minutes in Dhikr and Istighfar',
			'exceptions.network.title' => 'Network Error',
			'exceptions.network.message' => 'Please check your internet connection.',
			'exceptions.timeout.title' => 'Slow Internet',
			'exceptions.timeout.message' => 'Please check your internet connection.',
			'exceptions.server.title' => 'Server Error',
			'exceptions.server.message' => 'A server error has occurred.',
			'exceptions.unknown.title' => 'Unknown Error',
			'exceptions.unknown.message' => 'An unknown error has occurred.',
			'exceptions.custom.title' => 'Error',
			'exceptions.custom.message' => 'An error has occurred.',
			_ => null,
		};
	}
}
