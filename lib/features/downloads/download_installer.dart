import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'package:path/path.dart' as p;
import 'package:quran_app/features/downloads/download.dart';

/// Verifies [archivePath] and installs it at [targetPath], off the UI thread.
///
/// Everything is prepared next to the target and then renamed into place, so
/// the target is never half written. The archive is left alone: if the app dies
/// midway, installing again gives the same result.
Future<void> installArchive({
  required String archivePath,
  required String targetPath,
  required String sha256,
  bool unzip = true,
}) {
  return Isolate.run(() => _install(archivePath, targetPath, sha256, unzip));
}

Future<void> _install(
  String archivePath,
  String targetPath,
  String sha256,
  bool unzip,
) async {
  final staging = '$targetPath.installing';
  final previous = '$targetPath.previous';

  try {
    final digest = await crypto.sha256.bind(File(archivePath).openRead()).first;
    if (digest.toString() != sha256) {
      throw const DownloadException(DownloadError.corrupted, 'wrong checksum');
    }

    deletePath(staging);
    Directory(p.dirname(targetPath)).createSync(recursive: true);

    if (unzip) {
      _extract(archivePath, p.basename(targetPath), staging);
    } else {
      File(archivePath).copySync(staging);
    }

    deletePath(previous);
    _rename(targetPath, previous);
    _rename(staging, targetPath);
    deletePath(previous);
  } on DownloadException {
    rethrow;
  } on FileSystemException catch (e) {
    throw DownloadException(DownloadError.storage, e.toString());
  } catch (e) {
    // the error crosses isolates, so keep only its text
    throw DownloadException(DownloadError.corrupted, e.toString());
  } finally {
    try {
      deletePath(staging);
    } on FileSystemException {
      // cleared before the next install
    }
  }
}

/// Extracts the file or folder called [root] to [output].
void _extract(String archivePath, String root, String output) {
  final input = InputFileStream(archivePath);
  var count = 0;

  try {
    for (final entry in ZipDecoder().decodeStream(input)) {
      if (!entry.isFile) continue;

      final String filePath;
      if (entry.name == root) {
        filePath = output;
      } else if (entry.name.startsWith('$root/')) {
        filePath = p.normalize(
          p.join(output, entry.name.substring(root.length + 1)),
        );
        if (!p.isWithin(output, filePath)) {
          throw DownloadException(
            DownloadError.corrupted,
            'unsafe path ${entry.name}',
          );
        }
      } else {
        continue; // e.g. __MACOSX
      }

      Directory(p.dirname(filePath)).createSync(recursive: true);
      final file = OutputFileStream(filePath);
      try {
        entry.writeContent(file);
      } finally {
        file.closeSync();
      }
      count++;
    }
  } finally {
    input.closeSync();
  }

  if (count == 0) {
    throw DownloadException(DownloadError.corrupted, '$root is not in the zip');
  }
}

void _rename(String from, String to) {
  switch (FileSystemEntity.typeSync(from)) {
    case FileSystemEntityType.directory:
      Directory(from).renameSync(to);
    case FileSystemEntityType.file:
      File(from).renameSync(to);
    default:
      break;
  }
}

/// Deletes the file or folder at [path], if there is one.
void deletePath(String path) {
  switch (FileSystemEntity.typeSync(path)) {
    case FileSystemEntityType.directory:
      Directory(path).deleteSync(recursive: true);
    case FileSystemEntityType.notFound:
      break;
    default:
      File(path).deleteSync();
  }
}
