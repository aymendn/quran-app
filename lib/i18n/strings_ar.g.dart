///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsAr = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ar,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ar>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations

	/// ar: 'ar'
	String get languageCode => 'ar';

	/// ar: 'القرآن الكريم'
	String get appName => 'القرآن الكريم';

	/// ar: 'التالي'
	String get next => 'التالي';

	/// ar: 'مدنية'
	String get medinan => 'مدنية';

	/// ar: 'مكية'
	String get meccan => 'مكية';

	/// ar: 'التفسير'
	String get tafsir => 'التفسير';

	/// ar: 'إدارة الروايات'
	String get manageRiwayah => 'إدارة الروايات';

	/// ar: 'لحذف الرواية التي تقرأ بها، انتقل إلى غيرها أولًا.'
	String get manageRiwayahHint => 'لحذف الرواية التي تقرأ بها، انتقل إلى غيرها أولًا.';

	/// ar: 'تقرأ بها الآن'
	String get readingNow => 'تقرأ بها الآن';

	/// ar: 'اضغط للقراءة بها'
	String get tapToRead => 'اضغط للقراءة بها';

	/// ar: 'إدارة التفاسير'
	String get manageTafsir => 'إدارة التفاسير';

	/// ar: 'لا يوجد تفسيرات محملة بعد، يرجى إضافة تفسير من صفحة التفسير'
	String get noTafsir => 'لا يوجد تفسيرات محملة بعد، يرجى إضافة تفسير من صفحة التفسير';

	/// ar: 'اختر رواية'
	String get chooseRiwayah => 'اختر رواية';

	/// ar: 'جودة عالية'
	String get highQuality => 'جودة عالية';

	/// ar: 'جودة منخفضة'
	String get lowQuality => 'جودة منخفضة';

	/// ar: 'تأكيد الحذف'
	String get confirmDelete => 'تأكيد الحذف';

	/// ar: 'هل أنت متأكد أنك تريد حذف هذا العنصر؟'
	String get confirmDeleteMessage => 'هل أنت متأكد أنك تريد حذف هذا العنصر؟';

	/// ar: 'جارٍ التحميل'
	String get downloading => 'جارٍ التحميل';

	/// ar: 'حدث خطأ أثناء التحميل'
	String get downloadingErrorMessage => 'حدث خطأ أثناء التحميل';

	/// ar: 'إيقاف مؤقت'
	String get pause => 'إيقاف مؤقت';

	/// ar: 'استئناف'
	String get resume => 'استئناف';

	/// ar: 'في الانتظار'
	String get downloadQueued => 'في الانتظار';

	/// ar: 'انقطع الاتصال، تجري إعادة المحاولة'
	String get downloadRetrying => 'انقطع الاتصال، تجري إعادة المحاولة';

	/// ar: 'متوقف مؤقتًا'
	String get downloadPaused => 'متوقف مؤقتًا';

	/// ar: 'جارٍ التجهيز'
	String get downloadInstalling => 'جارٍ التجهيز';

	/// ar: 'اكتمل التنزيل'
	String get downloadFinished => 'اكتمل التنزيل';

	late final Translations$downloadErrors$ar downloadErrors = Translations$downloadErrors$ar.internal(_root);

	/// ar: 'الفهرس'
	String get index => 'الفهرس';

	/// ar: 'الشريط الجانبي'
	String get sidebar => 'الشريط الجانبي';

	/// ar: 'علامة'
	String get bookmark => 'علامة';

	/// ar: 'محفوظة'
	String get saved => 'محفوظة';

	/// ar: 'تم الحفظ هنا'
	String get savedHere => 'تم الحفظ هنا';

	/// ar: 'الإصدار $version'
	String version({required Object version}) => 'الإصدار ${version}';

	/// ar: 'الإعدادات'
	String get settings => 'الإعدادات';

	/// ar: 'المظهر'
	String get themeMode => 'المظهر';

	/// ar: 'فاتح'
	String get light => 'فاتح';

	/// ar: 'ورقي'
	String get sepia => 'ورقي';

	/// ar: 'داكن بصفحات ورقية'
	String get darkSepiaPages => 'داكن بصفحات ورقية';

	/// ar: 'داكن بصفحات بيضاء'
	String get darkWhitePages => 'داكن بصفحات بيضاء';

	/// ar: 'داكن هادئ'
	String get softDark => 'داكن هادئ';

	/// ar: 'داكن'
	String get dark => 'داكن';

	/// ar: 'درجة الاصفرار'
	String get warmth => 'درجة الاصفرار';

	/// ar: 'السطوع'
	String get brightness => 'السطوع';

	/// ar: 'تلقائي'
	String get auto => 'تلقائي';

	/// ar: 'مخصص'
	String get custom => 'مخصص';

	/// ar: 'اللون'
	String get color => 'اللون';

	late final Translations$colors$ar colors = Translations$colors$ar.internal(_root);

	/// ar: 'اللغة'
	String get language => 'اللغة';

	/// ar: 'Language'
	String get languageOtherLanguage => 'Language';

	/// ar: 'العربية'
	String get arabic => 'العربية';

	/// ar: 'الإنجليزية'
	String get english => 'الإنجليزية';

	/// ar: 'التنزيل مطلوب'
	String get downloadRequired => 'التنزيل مطلوب';

	/// ar: 'يجب تنزيل بعض الملفات قبل استخدام هذا التطبيق.'
	String get fileDownloadMessage => 'يجب تنزيل بعض الملفات قبل استخدام هذا التطبيق.';

	/// ar: 'تنزيل'
	String get download => 'تنزيل';

	/// ar: 'حجم الملف'
	String get fileSize => 'حجم الملف';

	/// ar: 'إلغاء'
	String get cancel => 'إلغاء';

	/// ar: 'السورة'
	String get chapter => 'السورة';

	/// ar: 'السور'
	String get chapters => 'السور';

	/// ar: 'سورة أو آية أو صفحة أو كلمة'
	String get searchHint => 'سورة أو آية أو صفحة أو كلمة';

	/// ar: 'عمليات البحث الأخيرة'
	String get recentSearches => 'عمليات البحث الأخيرة';

	/// ar: 'مسح'
	String get clear => 'مسح';

	/// ar: 'جرّب'
	String get searchExamples => 'جرّب';

	/// ar: 'الانتقال إلى'
	String get goTo => 'الانتقال إلى';

	/// ar: 'الكل'
	String get all => 'الكل';

	/// ar: 'عرض كل السور ($n)'
	String showAllSurahs({required Object n}) => 'عرض كل السور (${n})';

	/// ar: 'لا توجد نتائج'
	String get noResults => 'لا توجد نتائج';

	/// ar: 'جرّب كلمات أقل، أو اسم السورة مع رقم الآية، مثل: الكهف 10'
	String get noResultsHint => 'جرّب كلمات أقل، أو اسم السورة مع رقم الآية، مثل: الكهف 10';

	/// ar: 'عدد آيات سورة $surah: $n'
	String missingAyah({required Object surah, required Object n}) => 'عدد آيات سورة ${surah}: ${n}';

	/// ar: 'الأجزاء'
	String get juzAndQuarters => 'الأجزاء';

	/// ar: 'الصفحة $n'
	String pageNumber({required Object n}) => 'الصفحة ${n}';

	/// ar: 'الجزء $n'
	String juzNumber({required Object n}) => 'الجزء ${n}';

	/// ar: 'الحزب $n'
	String hizbNumber({required Object n}) => 'الحزب ${n}';

	/// ar: 'السورة $n'
	String surahNumber({required Object n}) => 'السورة ${n}';

	/// ar: 'الآية $n'
	String ayahNumber({required Object n}) => 'الآية ${n}';

	/// ar: '$surah، الآية $n'
	String surahAyah({required Object surah, required Object n}) => '${surah}، الآية ${n}';

	late final Translations$quarterOfHizb$ar quarterOfHizb = Translations$quarterOfHizb$ar.internal(_root);

	/// ar: 'العودة إلى الصفحة $n'
	String backToPage({required Object n}) => 'العودة إلى الصفحة ${n}';

	/// ar: 'بحث'
	String get search => 'بحث';

	/// ar: 'الصفحة'
	String get page => 'الصفحة';

	/// ar: 'الجزء'
	String get juz => 'الجزء';

	/// ar: 'الحزب'
	String get hizb => 'الحزب';

	/// ar: '$from إلى $to'
	String fromTo({required Object from, required Object to}) => '${from} إلى ${to}';

	/// ar: 'نُقلت من الصفحة $n'
	String bookmarkMoved({required Object n}) => 'نُقلت من الصفحة ${n}';

	/// ar: 'تراجع'
	String get undo => 'تراجع';

	/// ar: 'الصفحة التالية'
	String get nextPage => 'الصفحة التالية';

	/// ar: 'الصفحة السابقة'
	String get previousPage => 'الصفحة السابقة';

	/// ar: 'صفحات كاملة'
	String get fitPages => 'صفحات كاملة';

	/// ar: 'صفحة أكبر'
	String get fitWidth => 'صفحة أكبر';

	/// ar: 'تأثير تقليب الصفحات'
	String get pageFlip => 'تأثير تقليب الصفحات';

	late final Translations$memorize$ar memorize = Translations$memorize$ar.internal(_root);

	/// ar: 'نسخ الآية'
	String get copyAyah => 'نسخ الآية';

	/// ar: 'مشاركة الآية'
	String get shareAyah => 'مشاركة الآية';

	/// ar: 'نسخ رقم الصفحة'
	String get copyPageNumber => 'نسخ رقم الصفحة';

	/// ar: 'تم النسخ'
	String get copied => 'تم النسخ';

	/// ar: 'إزالة العلامة'
	String get removeBookmark => 'إزالة العلامة';

	/// ar: 'ملء الشاشة'
	String get fullScreen => 'ملء الشاشة';

	/// ar: 'الخروج من ملء الشاشة'
	String get exitFullScreen => 'الخروج من ملء الشاشة';

	late final Translations$shortcuts$ar shortcuts = Translations$shortcuts$ar.internal(_root);
	late final Translations$wird$ar wird = Translations$wird$ar.internal(_root);
	late final Translations$autoTheme$ar autoTheme = Translations$autoTheme$ar.internal(_root);

	/// ar: 'أنت هنا'
	String get youAreHere => 'أنت هنا';

	/// ar: 'الانتقال إليها'
	String get goToThisPage => 'الانتقال إليها';

	/// ar: 'السورة'
	String get surah => 'السورة';

	/// ar: 'الآية'
	String get ayah => 'الآية';

	/// ar: 'الآية'
	String get verse => 'الآية';

	/// ar: 'الآيات'
	String get verses => 'الآيات';

	/// ar: '(one) {آية واحدة} (two) {آيتان} (few) {$n آيات} (other) {$n آية}'
	String verseCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(n,
		one: 'آية واحدة',
		two: 'آيتان',
		few: '${n} آيات',
		other: '${n} آية',
	);

	/// ar: 'الكلمة'
	String get word => 'الكلمة';

	/// ar: 'إعادة المحاولة'
	String get retry => 'إعادة المحاولة';

	/// ar: 'استثمر دقائق الانتظار بالذكر و الاستغفار'
	String get downloadWaitingMessage => 'استثمر دقائق الانتظار بالذكر و الاستغفار';

	late final Translations$exceptions$ar exceptions = Translations$exceptions$ar.internal(_root);
}

// Path: downloadErrors
class Translations$downloadErrors$ar {
	Translations$downloadErrors$ar.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// ar: 'انقطع الاتصال بالإنترنت'
	String get network => 'انقطع الاتصال بالإنترنت';

	/// ar: 'الملف غير متاح حاليًا'
	String get server => 'الملف غير متاح حاليًا';

	/// ar: 'لا توجد مساحة كافية على الجهاز'
	String get storage => 'لا توجد مساحة كافية على الجهاز';

	/// ar: 'الملف المحمّل تالف'
	String get corrupted => 'الملف المحمّل تالف';
}

// Path: colors
class Translations$colors$ar {
	Translations$colors$ar.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// ar: 'زمردي'
	String get emerald => 'زمردي';

	/// ar: 'اللون الأصلي'
	String get emeraldHint => 'اللون الأصلي';

	/// ar: 'أزرق'
	String get blue => 'أزرق';

	/// ar: 'برتقالي'
	String get orange => 'برتقالي';

	/// ar: 'أحادي اللون'
	String get monochrome => 'أحادي اللون';

	/// ar: 'متكيّف'
	String get adaptive => 'متكيّف';

	/// ar: 'يتبع لون جهازك'
	String get adaptiveHint => 'يتبع لون جهازك';
}

// Path: quarterOfHizb
class Translations$quarterOfHizb$ar {
	Translations$quarterOfHizb$ar.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// ar: 'الحزب $n'
	String first({required Object n}) => 'الحزب ${n}';

	/// ar: 'ربع الحزب $n'
	String second({required Object n}) => 'ربع الحزب ${n}';

	/// ar: 'نصف الحزب $n'
	String third({required Object n}) => 'نصف الحزب ${n}';

	/// ar: 'ثلاثة أرباع الحزب $n'
	String fourth({required Object n}) => 'ثلاثة أرباع الحزب ${n}';
}

// Path: memorize
class Translations$memorize$ar {
	Translations$memorize$ar.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// ar: 'تسميع'
	String get title => 'تسميع';

	/// ar: 'آية'
	String get byVerse => 'آية';

	/// ar: 'سطر'
	String get byLine => 'سطر';

	/// ar: 'اضغط لإظهار الآية التالية، واضغط مطولًا لاختيار آية'
	String get verseHint => 'اضغط لإظهار الآية التالية، واضغط مطولًا لاختيار آية';

	/// ar: 'اضغط لإظهار السطر التالي، واضغط مطولًا لاختيار سطر'
	String get lineHint => 'اضغط لإظهار السطر التالي، واضغط مطولًا لاختيار سطر';

	/// ar: 'إخفاء الأخيرة'
	String get hideLast => 'إخفاء الأخيرة';

	/// ar: 'إظهار الصفحة'
	String get showAll => 'إظهار الصفحة';

	/// ar: 'إخفاء الصفحة'
	String get hideAll => 'إخفاء الصفحة';

	/// ar: 'إنهاء التسميع'
	String get stop => 'إنهاء التسميع';
}

// Path: shortcuts
class Translations$shortcuts$ar {
	Translations$shortcuts$ar.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// ar: 'اختصارات لوحة المفاتيح'
	String get title => 'اختصارات لوحة المفاتيح';

	/// ar: 'مسافة'
	String get space => 'مسافة';

	/// ar: 'أسفل الصفحة ثم التالية'
	String get down => 'أسفل الصفحة ثم التالية';

	/// ar: 'أعلى الصفحة ثم السابقة'
	String get up => 'أعلى الصفحة ثم السابقة';

	/// ar: 'إغلاق أو الخروج من ملء الشاشة'
	String get close => 'إغلاق أو الخروج من ملء الشاشة';

	/// ar: 'بدء أو إيقاف'
	String get startStop => 'بدء أو إيقاف';

	/// ar: 'إظهار التالي'
	String get showNext => 'إظهار التالي';
}

// Path: wird
class Translations$wird$ar {
	Translations$wird$ar.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// ar: 'الورد اليومي'
	String get title => 'الورد اليومي';

	/// ar: 'بدون'
	String get off => 'بدون';

	/// ar: '(one) {ختمة في يوم واحد} (two) {ختمة في يومين} (few) {ختمة في $n أيام} (other) {ختمة في $n يومًا}'
	String finishIn({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(n,
		one: 'ختمة في يوم واحد',
		two: 'ختمة في يومين',
		few: 'ختمة في ${n} أيام',
		other: 'ختمة في ${n} يومًا',
	);

	/// ar: '(one) {صفحة في اليوم} (two) {صفحتان في اليوم} (few) {$n صفحات في اليوم} (other) {$n صفحة في اليوم}'
	String pagesADay({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(n,
		one: 'صفحة في اليوم',
		two: 'صفحتان في اليوم',
		few: '${n} صفحات في اليوم',
		other: '${n} صفحة في اليوم',
	);

	/// ar: 'ورد اليوم: $n من $goal'
	String progress({required Object n, required Object goal}) => 'ورد اليوم: ${n} من ${goal}';

	/// ar: 'أتممت ورد اليوم'
	String get done => 'أتممت ورد اليوم';
}

// Path: autoTheme
class Translations$autoTheme$ar {
	Translations$autoTheme$ar.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// ar: 'اتباع الجهاز'
	String get title => 'اتباع الجهاز';

	/// ar: 'تختار الآن للوضع الفاتح'
	String get light => 'تختار الآن للوضع الفاتح';

	/// ar: 'تختار الآن للوضع الداكن'
	String get dark => 'تختار الآن للوضع الداكن';
}

// Path: exceptions
class Translations$exceptions$ar {
	Translations$exceptions$ar.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$exceptions$network$ar network = Translations$exceptions$network$ar.internal(_root);
	late final Translations$exceptions$timeout$ar timeout = Translations$exceptions$timeout$ar.internal(_root);
	late final Translations$exceptions$server$ar server = Translations$exceptions$server$ar.internal(_root);
	late final Translations$exceptions$unknown$ar unknown = Translations$exceptions$unknown$ar.internal(_root);
	late final Translations$exceptions$custom$ar custom = Translations$exceptions$custom$ar.internal(_root);
}

// Path: exceptions.network
class Translations$exceptions$network$ar {
	Translations$exceptions$network$ar.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// ar: 'خطأ في الشبكة'
	String get title => 'خطأ في الشبكة';

	/// ar: 'يرجى التحقق من اتصال الإنترنت.'
	String get message => 'يرجى التحقق من اتصال الإنترنت.';
}

// Path: exceptions.timeout
class Translations$exceptions$timeout$ar {
	Translations$exceptions$timeout$ar.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// ar: 'اتصال بطيء بالإنترنت'
	String get title => 'اتصال بطيء بالإنترنت';

	/// ar: 'يرجى التحقق من اتصال الإنترنت.'
	String get message => 'يرجى التحقق من اتصال الإنترنت.';
}

// Path: exceptions.server
class Translations$exceptions$server$ar {
	Translations$exceptions$server$ar.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// ar: 'خطأ في الخادم'
	String get title => 'خطأ في الخادم';

	/// ar: 'حدث خطأ في الخادم.'
	String get message => 'حدث خطأ في الخادم.';
}

// Path: exceptions.unknown
class Translations$exceptions$unknown$ar {
	Translations$exceptions$unknown$ar.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// ar: 'خطأ غير معروف'
	String get title => 'خطأ غير معروف';

	/// ar: 'حدث خطأ غير معروف.'
	String get message => 'حدث خطأ غير معروف.';
}

// Path: exceptions.custom
class Translations$exceptions$custom$ar {
	Translations$exceptions$custom$ar.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// ar: 'خطأ'
	String get title => 'خطأ';

	/// ar: 'حدث خطأ.'
	String get message => 'حدث خطأ.';
}

/// The flat map containing all translations for locale <ar>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'languageCode' => 'ar',
			'appName' => 'القرآن الكريم',
			'next' => 'التالي',
			'medinan' => 'مدنية',
			'meccan' => 'مكية',
			'tafsir' => 'التفسير',
			'manageRiwayah' => 'إدارة الروايات',
			'manageRiwayahHint' => 'لحذف الرواية التي تقرأ بها، انتقل إلى غيرها أولًا.',
			'readingNow' => 'تقرأ بها الآن',
			'tapToRead' => 'اضغط للقراءة بها',
			'manageTafsir' => 'إدارة التفاسير',
			'noTafsir' => 'لا يوجد تفسيرات محملة بعد، يرجى إضافة تفسير من صفحة التفسير',
			'chooseRiwayah' => 'اختر رواية',
			'highQuality' => 'جودة عالية',
			'lowQuality' => 'جودة منخفضة',
			'confirmDelete' => 'تأكيد الحذف',
			'confirmDeleteMessage' => 'هل أنت متأكد أنك تريد حذف هذا العنصر؟',
			'downloading' => 'جارٍ التحميل',
			'downloadingErrorMessage' => 'حدث خطأ أثناء التحميل',
			'pause' => 'إيقاف مؤقت',
			'resume' => 'استئناف',
			'downloadQueued' => 'في الانتظار',
			'downloadRetrying' => 'انقطع الاتصال، تجري إعادة المحاولة',
			'downloadPaused' => 'متوقف مؤقتًا',
			'downloadInstalling' => 'جارٍ التجهيز',
			'downloadFinished' => 'اكتمل التنزيل',
			'downloadErrors.network' => 'انقطع الاتصال بالإنترنت',
			'downloadErrors.server' => 'الملف غير متاح حاليًا',
			'downloadErrors.storage' => 'لا توجد مساحة كافية على الجهاز',
			'downloadErrors.corrupted' => 'الملف المحمّل تالف',
			'index' => 'الفهرس',
			'sidebar' => 'الشريط الجانبي',
			'bookmark' => 'علامة',
			'saved' => 'محفوظة',
			'savedHere' => 'تم الحفظ هنا',
			'version' => ({required Object version}) => 'الإصدار ${version}',
			'settings' => 'الإعدادات',
			'themeMode' => 'المظهر',
			'light' => 'فاتح',
			'sepia' => 'ورقي',
			'darkSepiaPages' => 'داكن بصفحات ورقية',
			'darkWhitePages' => 'داكن بصفحات بيضاء',
			'softDark' => 'داكن هادئ',
			'dark' => 'داكن',
			'warmth' => 'درجة الاصفرار',
			'brightness' => 'السطوع',
			'auto' => 'تلقائي',
			'custom' => 'مخصص',
			'color' => 'اللون',
			'colors.emerald' => 'زمردي',
			'colors.emeraldHint' => 'اللون الأصلي',
			'colors.blue' => 'أزرق',
			'colors.orange' => 'برتقالي',
			'colors.monochrome' => 'أحادي اللون',
			'colors.adaptive' => 'متكيّف',
			'colors.adaptiveHint' => 'يتبع لون جهازك',
			'language' => 'اللغة',
			'languageOtherLanguage' => 'Language',
			'arabic' => 'العربية',
			'english' => 'الإنجليزية',
			'downloadRequired' => 'التنزيل مطلوب',
			'fileDownloadMessage' => 'يجب تنزيل بعض الملفات قبل استخدام هذا التطبيق.',
			'download' => 'تنزيل',
			'fileSize' => 'حجم الملف',
			'cancel' => 'إلغاء',
			'chapter' => 'السورة',
			'chapters' => 'السور',
			'searchHint' => 'سورة أو آية أو صفحة أو كلمة',
			'recentSearches' => 'عمليات البحث الأخيرة',
			'clear' => 'مسح',
			'searchExamples' => 'جرّب',
			'goTo' => 'الانتقال إلى',
			'all' => 'الكل',
			'showAllSurahs' => ({required Object n}) => 'عرض كل السور (${n})',
			'noResults' => 'لا توجد نتائج',
			'noResultsHint' => 'جرّب كلمات أقل، أو اسم السورة مع رقم الآية، مثل: الكهف 10',
			'missingAyah' => ({required Object surah, required Object n}) => 'عدد آيات سورة ${surah}: ${n}',
			'juzAndQuarters' => 'الأجزاء',
			'pageNumber' => ({required Object n}) => 'الصفحة ${n}',
			'juzNumber' => ({required Object n}) => 'الجزء ${n}',
			'hizbNumber' => ({required Object n}) => 'الحزب ${n}',
			'surahNumber' => ({required Object n}) => 'السورة ${n}',
			'ayahNumber' => ({required Object n}) => 'الآية ${n}',
			'surahAyah' => ({required Object surah, required Object n}) => '${surah}، الآية ${n}',
			'quarterOfHizb.first' => ({required Object n}) => 'الحزب ${n}',
			'quarterOfHizb.second' => ({required Object n}) => 'ربع الحزب ${n}',
			'quarterOfHizb.third' => ({required Object n}) => 'نصف الحزب ${n}',
			'quarterOfHizb.fourth' => ({required Object n}) => 'ثلاثة أرباع الحزب ${n}',
			'backToPage' => ({required Object n}) => 'العودة إلى الصفحة ${n}',
			'search' => 'بحث',
			'page' => 'الصفحة',
			'juz' => 'الجزء',
			'hizb' => 'الحزب',
			'fromTo' => ({required Object from, required Object to}) => '${from} إلى ${to}',
			'bookmarkMoved' => ({required Object n}) => 'نُقلت من الصفحة ${n}',
			'undo' => 'تراجع',
			'nextPage' => 'الصفحة التالية',
			'previousPage' => 'الصفحة السابقة',
			'fitPages' => 'صفحات كاملة',
			'fitWidth' => 'صفحة أكبر',
			'pageFlip' => 'تأثير تقليب الصفحات',
			'memorize.title' => 'تسميع',
			'memorize.byVerse' => 'آية',
			'memorize.byLine' => 'سطر',
			'memorize.verseHint' => 'اضغط لإظهار الآية التالية، واضغط مطولًا لاختيار آية',
			'memorize.lineHint' => 'اضغط لإظهار السطر التالي، واضغط مطولًا لاختيار سطر',
			'memorize.hideLast' => 'إخفاء الأخيرة',
			'memorize.showAll' => 'إظهار الصفحة',
			'memorize.hideAll' => 'إخفاء الصفحة',
			'memorize.stop' => 'إنهاء التسميع',
			'copyAyah' => 'نسخ الآية',
			'shareAyah' => 'مشاركة الآية',
			'copyPageNumber' => 'نسخ رقم الصفحة',
			'copied' => 'تم النسخ',
			'removeBookmark' => 'إزالة العلامة',
			'fullScreen' => 'ملء الشاشة',
			'exitFullScreen' => 'الخروج من ملء الشاشة',
			'shortcuts.title' => 'اختصارات لوحة المفاتيح',
			'shortcuts.space' => 'مسافة',
			'shortcuts.down' => 'أسفل الصفحة ثم التالية',
			'shortcuts.up' => 'أعلى الصفحة ثم السابقة',
			'shortcuts.close' => 'إغلاق أو الخروج من ملء الشاشة',
			'shortcuts.startStop' => 'بدء أو إيقاف',
			'shortcuts.showNext' => 'إظهار التالي',
			'wird.title' => 'الورد اليومي',
			'wird.off' => 'بدون',
			'wird.finishIn' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(n, one: 'ختمة في يوم واحد', two: 'ختمة في يومين', few: 'ختمة في ${n} أيام', other: 'ختمة في ${n} يومًا', ), 
			'wird.pagesADay' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(n, one: 'صفحة في اليوم', two: 'صفحتان في اليوم', few: '${n} صفحات في اليوم', other: '${n} صفحة في اليوم', ), 
			'wird.progress' => ({required Object n, required Object goal}) => 'ورد اليوم: ${n} من ${goal}',
			'wird.done' => 'أتممت ورد اليوم',
			'autoTheme.title' => 'اتباع الجهاز',
			'autoTheme.light' => 'تختار الآن للوضع الفاتح',
			'autoTheme.dark' => 'تختار الآن للوضع الداكن',
			'youAreHere' => 'أنت هنا',
			'goToThisPage' => 'الانتقال إليها',
			'surah' => 'السورة',
			'ayah' => 'الآية',
			'verse' => 'الآية',
			'verses' => 'الآيات',
			'verseCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(n, one: 'آية واحدة', two: 'آيتان', few: '${n} آيات', other: '${n} آية', ), 
			'word' => 'الكلمة',
			'retry' => 'إعادة المحاولة',
			'downloadWaitingMessage' => 'استثمر دقائق الانتظار بالذكر و الاستغفار',
			'exceptions.network.title' => 'خطأ في الشبكة',
			'exceptions.network.message' => 'يرجى التحقق من اتصال الإنترنت.',
			'exceptions.timeout.title' => 'اتصال بطيء بالإنترنت',
			'exceptions.timeout.message' => 'يرجى التحقق من اتصال الإنترنت.',
			'exceptions.server.title' => 'خطأ في الخادم',
			'exceptions.server.message' => 'حدث خطأ في الخادم.',
			'exceptions.unknown.title' => 'خطأ غير معروف',
			'exceptions.unknown.message' => 'حدث خطأ غير معروف.',
			'exceptions.custom.title' => 'خطأ',
			'exceptions.custom.message' => 'حدث خطأ.',
			_ => null,
		};
	}
}
