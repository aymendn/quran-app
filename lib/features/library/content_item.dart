import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:quran_app/features/downloads/download.dart';
import 'package:quran_app/features/onboarding/domain/multi_language_model.dart';
import 'package:quran_app/i18n/strings.g.dart';

enum ContentType {
  riwayah,
  tafsir,
  text;

  /// From a type of the catalog, which may end with the format of its file, as
  /// in `tafsir.quranenc`. Null if this version of the app can't read it.
  static ContentType? parse(String type) => switch (type) {
        'tafsir.quranenc' => tafsir,
        _ => values.asNameMap()[type],
      };
}

/// An entry of the catalog: a riwayah, a tafsir or a Quran text.
class ContentItem extends Equatable {
  const ContentItem._({
    required this.id,
    required this.type,
    required this.version,
    required this.name,
    required this.description,
    required this.quality,
    required this.size,
    required this.json,
  });

  final String id;
  final ContentType type;
  final int version;
  final MultiLanguageModel name;
  final MultiLanguageModel description;

  /// `high` or `low`, for riwayahs.
  final String? quality;

  /// Download size in bytes.
  final int size;
  final Map<String, dynamic> json;

  factory ContentItem.fromJson(Map<String, dynamic> json) => ContentItem._(
        id: json['id'] as String,
        type: ContentType.parse(json['type'] as String)!,
        version: json['version'] as int,
        name: MultiLanguageModel.fromJson(_map(json['name'])),
        description: MultiLanguageModel.fromJson(_map(json['description'])),
        quality: json['quality'] as String?,
        size: json['size'] as int? ?? 0,
        json: json,
      );

  Map<String, dynamic> get _content => _map(json['content']);

  /// Where it is installed, relative to the app support folder.
  String get path =>
      '${type.name}/${_content['directory'] ?? _content['file']}';

  /// How the verses are numbered: `hafs` or `warsh`.
  String get numbering =>
      json['numbering'] as String? ?? (id.contains('warsh') ? 'warsh' : 'hafs');

  /// Whether the database is as QuranEnc.com publishes it. They ask that it is
  /// not modified.
  bool get isFromQuranEnc => json['type'] == 'tafsir.quranenc';

  int get pageCount => _content['pageCount'] as int? ?? 604;

  /// Path of a page of a riwayah, relative to the app support folder.
  String pagePath(int page) {
    final digits = _content['pageDigits'] as int? ?? 1;
    final name = '$page'.padLeft(digits, '0');
    return '$path/${_content['pagePrefix'] ?? ''}$name.'
        '${_content['pageExtension'] ?? 'jpg'}';
  }

  String qualityDisplayText(BuildContext context) =>
      quality == 'high' ? context.t.highQuality : context.t.lowQuality;

  /// Isolated from the text direction, so Arabic doesn't show "MB 1.5".
  String get sizeText =>
      '\u2066${(size / 1000000).toStringAsFixed(1)} MB\u2069';

  Download toDownload() => Download(
        id: id,
        title: LocaleSettings.currentLocale == AppLocale.ar
            ? name.arabic
            : name.english,
        urls: (json['urls'] as List? ?? const []).cast<String>(),
        path: path,
        sha256: json['sha256'] as String? ?? '',
        version: version,
        size: size,
        data: json,
      );

  static Map<String, dynamic> _map(Object? value) =>
      (value as Map?)?.cast<String, dynamic>() ?? const {};

  @override
  List<Object?> get props => [id, version];
}
