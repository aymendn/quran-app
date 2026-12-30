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
	@override String get next => 'Next';
	@override String get medinan => 'Medinan';
	@override String get meccan => 'Meccan';
	@override String get tafsir => 'Tafsir';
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
	@override String get bookmark => 'Bookmark';
	@override String get saveBookmark => 'Save Here';
	@override String get goToBookmark => 'Go To Bookmark';
	@override String get savedHere => 'Saved Here';
	@override String get savedInPage => 'Saved In Page';
	@override String get settings => 'Settings';
	@override String get themeMode => 'Theme Mode';
	@override String get chooseThemeMode => 'Choose Theme Mode';
	@override String get light => 'Light';
	@override String get dark => 'Dark';
	@override String get language => 'Language';
	@override String get languageOtherLanguage => 'اللغة';
	@override String get chooseLanguage => 'Choose Language';
	@override String get arabic => 'Arabic';
	@override String get arabicOtherLanguage => 'العربية';
	@override String get english => 'English';
	@override String get englishOtherLanguage => 'الإنجليزية';
	@override String get downloadRequired => 'Download Required';
	@override String get fileDownloadMessage => 'Some files need to be downloaded before using this app.';
	@override String get download => 'Download';
	@override String get fileSize => 'File Size';
	@override String get save => 'Save';
	@override String get cancel => 'Cancel';
	@override String get chapter => 'Chapter';
	@override String get chapters => 'Chapters';
	@override String get quarters => 'Quraters';
	@override String get comingSoon => 'Comming Soon!';
	@override String get comingSoonMessage => 'This feature is not yet implemented. It will be added in the next update.';
	@override String get search => 'Search';
	@override String get page => 'Page';
	@override String get juz => 'Juz';
	@override String get surah => 'Surah';
	@override String get ayah => 'Ayah';
	@override String get verse => 'Verse';
	@override String get verses => 'Verses';
	@override String verseCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 Verse',
		other: '${n} Verses',
	);
	@override String get word => 'Word';
	@override String get retry => 'Retry';
	@override String get downloadWaitingMessage => 'Invest waiting minutes in Dhikr and Istighfar';
	@override late final _Translations$exceptions$en exceptions = _Translations$exceptions$en._(_root);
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
			'next' => 'Next',
			'medinan' => 'Medinan',
			'meccan' => 'Meccan',
			'tafsir' => 'Tafsir',
			'manageTafsir' => 'Manage Tafsirs',
			'noTafsir' => 'No Tafsirs downloaded yet, please add a tafsir from the tafsir page.',
			'chooseRiwayah' => 'Choose Riwayah',
			'highQuality' => 'High Quality',
			'lowQuality' => 'Low Quality',
			'confirmDelete' => 'Confirm Delete',
			'confirmDeleteMessage' => 'Are you sure you want to delete this item?',
			'downloading' => 'Downloading',
			'downloadingErrorMessage' => 'An error occurred while downloading',
			'index' => 'Index',
			'bookmark' => 'Bookmark',
			'saveBookmark' => 'Save Here',
			'goToBookmark' => 'Go To Bookmark',
			'savedHere' => 'Saved Here',
			'savedInPage' => 'Saved In Page',
			'settings' => 'Settings',
			'themeMode' => 'Theme Mode',
			'chooseThemeMode' => 'Choose Theme Mode',
			'light' => 'Light',
			'dark' => 'Dark',
			'language' => 'Language',
			'languageOtherLanguage' => 'اللغة',
			'chooseLanguage' => 'Choose Language',
			'arabic' => 'Arabic',
			'arabicOtherLanguage' => 'العربية',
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
			'english' => 'English',
			'englishOtherLanguage' => 'الإنجليزية',
			'downloadRequired' => 'Download Required',
			'fileDownloadMessage' => 'Some files need to be downloaded before using this app.',
			'download' => 'Download',
			'fileSize' => 'File Size',
			'save' => 'Save',
			'cancel' => 'Cancel',
			'chapter' => 'Chapter',
			'chapters' => 'Chapters',
			'quarters' => 'Quraters',
			'comingSoon' => 'Comming Soon!',
			'comingSoonMessage' => 'This feature is not yet implemented. It will be added in the next update.',
			'search' => 'Search',
			'page' => 'Page',
			'juz' => 'Juz',
			'surah' => 'Surah',
			'ayah' => 'Ayah',
			'verse' => 'Verse',
			'verses' => 'Verses',
			'verseCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 Verse', other: '${n} Verses', ), 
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
