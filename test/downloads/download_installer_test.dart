import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:quran_app/features/downloads/download.dart';
import 'package:quran_app/features/downloads/download_installer.dart';

void main() {
  late Directory temp;
  late String archivePath;
  late String targetPath;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('installer');
    archivePath = p.join(temp.path, 'item.zip');
    targetPath = p.join(temp.path, 'riwayah', 'item');
  });
  tearDown(() => temp.deleteSync(recursive: true));

  String writeZip(Map<String, String> files) {
    final archive = Archive();
    files.forEach((name, text) => archive.add(ArchiveFile.string(name, text)));
    final bytes = ZipEncoder().encodeBytes(archive);
    File(archivePath).writeAsBytesSync(bytes);
    return crypto.sha256.convert(bytes).toString();
  }

  Future<void> install(String sha256, {bool unzip = true}) => installArchive(
        archivePath: archivePath,
        targetPath: targetPath,
        sha256: sha256,
        unzip: unzip,
      );

  Matcher failsWith(DownloadError error) => throwsA(
        isA<DownloadException>().having((e) => e.error, 'error', error),
      );

  String read(String name) =>
      File(p.join(targetPath, name)).readAsStringSync();

  /// Nothing but the archive and the target may be left behind.
  void expectNoLeftovers() {
    final folder = Directory(p.dirname(targetPath));
    if (!folder.existsSync()) return;
    expect(
      folder.listSync().map((e) => p.basename(e.path)),
      everyElement('item'),
    );
  }

  test('installs a folder and ignores other entries', () async {
    await install(writeZip({'item/1.jpg': 'one', '__MACOSX/1.jpg': 'junk'}));

    expect(read('1.jpg'), 'one');
    expect(Directory(targetPath).listSync(), hasLength(1));
    expect(File(archivePath).existsSync(), isTrue);
    expectNoLeftovers();
  });

  test('installs a single file', () async {
    targetPath = p.join(temp.path, 'tafsir', 'item');
    await install(writeZip({'item': 'database'}));
    expect(File(targetPath).readAsStringSync(), 'database');
  });

  test('installs a file that is not a zip', () async {
    File(archivePath).writeAsStringSync('audio');
    final sha256 = crypto.sha256.convert('audio'.codeUnits).toString();
    await install(sha256, unzip: false);
    expect(File(targetPath).readAsStringSync(), 'audio');
  });

  test('replaces the previous version completely', () async {
    await install(writeZip({'item/1.jpg': 'old', 'item/2.jpg': 'old'}));
    await install(writeZip({'item/1.jpg': 'new'}));

    expect(read('1.jpg'), 'new');
    expect(File(p.join(targetPath, '2.jpg')).existsSync(), isFalse);
    expectNoLeftovers();
  });

  test('a damaged file leaves the installed version alone', () async {
    await install(writeZip({'item/1.jpg': 'old'}));
    writeZip({'item/1.jpg': 'new'});

    await expectLater(install('0' * 64), failsWith(DownloadError.corrupted));
    expect(read('1.jpg'), 'old');
    expectNoLeftovers();
  });

  test('rejects a zip without the expected content', () async {
    final sha256 = writeZip({'other/1.jpg': 'one'});
    await expectLater(install(sha256), failsWith(DownloadError.corrupted));
    expect(Directory(targetPath).existsSync(), isFalse);
  });

  test('never writes outside the target', () async {
    final sha256 = writeZip({'item/../../evil.txt': 'evil'});
    await expectLater(install(sha256), failsWith(DownloadError.corrupted));
    expect(File(p.join(temp.path, 'evil.txt')).existsSync(), isFalse);
    expectNoLeftovers();
  });

  test('cleans up after a crash midway', () async {
    Directory('$targetPath.installing').createSync(recursive: true);
    File(p.join('$targetPath.installing', 'half.jpg')).writeAsStringSync('x');
    Directory('$targetPath.previous').createSync();

    await install(writeZip({'item/1.jpg': 'one'}));
    expect(Directory(targetPath).listSync(), hasLength(1));
    expectNoLeftovers();
  });

  test('a missing archive is a storage error', () async {
    await expectLater(install('0' * 64), failsWith(DownloadError.storage));
  });
}
