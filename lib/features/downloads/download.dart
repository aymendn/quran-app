import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:path/path.dart' as p;

/// Describes anything the app can download and install.
///
/// It travels with the native task as metadata, so a download that finishes
/// while the app is closed can still be installed on the next launch, offline.
class Download extends Equatable {
  const Download({
    required this.id,
    required this.title,
    required this.urls,
    required this.path,
    required this.sha256,
    this.version = 1,
    this.size = 0,
    this.unzip = true,
    this.data = const {},
  });

  final String id;

  /// Shown in the system notification.
  final String title;

  /// The same file on different hosts, tried in order.
  final List<String> urls;

  /// Where the result is installed, relative to the app support folder.
  ///
  /// When [unzip] is true, the archive must hold a file or folder with this
  /// path's last segment as its name.
  final String path;

  /// Checksum of the downloaded file.
  final String sha256;

  /// Published files never change; a new file gets a higher version.
  final int version;

  /// Size of the downloaded file in bytes.
  final int size;
  final bool unzip;

  /// Anything the caller wants back once it is installed.
  final Map<String, dynamic> data;

  /// Name of the downloaded file while it waits to be installed.
  String get archiveName => '$id.v$version${p.extension(Uri.parse(urls.first).path)}';

  factory Download.fromJson(Map<String, dynamic> json) => Download(
        id: json['id'] as String,
        title: json['title'] as String,
        urls: (json['urls'] as List).cast<String>(),
        path: json['path'] as String,
        sha256: json['sha256'] as String,
        version: json['version'] as int,
        size: json['size'] as int,
        unzip: json['unzip'] as bool,
        data: (json['data'] as Map).cast<String, dynamic>(),
      );

  factory Download.decode(String source) =>
      Download.fromJson(jsonDecode(source) as Map<String, dynamic>);

  String encode() => jsonEncode({
        'id': id,
        'title': title,
        'urls': urls,
        'path': path,
        'sha256': sha256,
        'version': version,
        'size': size,
        'unzip': unzip,
        'data': data,
      });

  @override
  List<Object?> get props => [id, version];
}

enum DownloadStatus {
  /// Not downloaded.
  none,

  /// Waiting for its turn, or for the system to start it.
  queued,
  running,

  /// The connection dropped; it will retry by itself.
  retrying,
  paused,

  /// Downloaded; being verified and unpacked.
  installing,
  installed,
  failed;

  bool get isActive => switch (this) {
        queued || running || retrying || paused || installing => true,
        none || installed || failed => false,
      };
}

enum DownloadError { network, server, storage, corrupted }

class DownloadState extends Equatable {
  const DownloadState({
    this.status = DownloadStatus.none,
    this.progress = 0,
    this.error,
    this.installed,
  });

  final DownloadStatus status;

  /// From 0 to 1.
  final double progress;

  /// Set when [status] is [DownloadStatus.failed].
  final DownloadError? error;

  /// The version on the device. It stays usable while an update downloads.
  final Download? installed;

  bool get isInstalled => installed != null;
  int get percent => (progress * 100).floor();

  @override
  List<Object?> get props => [status, progress, error, installed];
}

class DownloadException implements Exception {
  const DownloadException(this.error, [this.cause]);

  final DownloadError error;
  final Object? cause;

  @override
  String toString() => 'DownloadException(${error.name}, $cause)';
}
