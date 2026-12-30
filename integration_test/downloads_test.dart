import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:background_downloader/background_downloader.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:integration_test/integration_test.dart';
import 'package:quran_app/features/downloads/download.dart';
import 'package:quran_app/features/downloads/download_manager.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/utils/io.dart';

/// Runs real downloads against a local server. Desktop only, as phones don't
/// allow plain http: `flutter test integration_test -d macos`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late _Server server;
  late ProviderContainer container;
  var counter = 0;

  DownloadManager manager() => container.read(downloadsProvider.notifier);
  DownloadState stateOf(String id) => container.read(downloadProvider(id));

  Future<void> launch() async {
    container = ProviderContainer();
    await manager().init();
  }

  Future<void> until(bool Function() condition, String what) async {
    final deadline = DateTime.now().add(const Duration(seconds: 100));
    while (!condition()) {
      if (DateTime.now().isAfter(deadline)) {
        fail('timed out: $what (${container.read(downloadsProvider)})');
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }

  Future<void> untilStatus(String id, DownloadStatus status) =>
      until(() => stateOf(id).status == status, '$id ${status.name}');

  Download item(List<String> paths, {int version = 1, String? id}) {
    id ??= 'item${counter++}';
    return Download(
      id: id,
      title: id,
      urls: [for (final path in paths) server.url(path)],
      path: 'test/content',
      sha256: server.sha256,
      version: version,
    );
  }

  bool isOnDisk() => File(
        IO.joinPaths(IO.supportFolderPath, 'test', 'content', '1.jpg'),
      ).existsSync();

  List<FileSystemEntity> archives() {
    final folder = Directory(IO.joinPaths(IO.supportFolderPath, 'downloads'));
    return folder.existsSync() ? folder.listSync() : [];
  }

  setUpAll(() async {
    await IO.init();
    await SharedPreferencesService.init();
    server = await _Server.start();
  });

  setUp(() async {
    await FileDownloader().database.deleteAllRecords();
    await SharedPreferencesService.setInstalled([]);
    for (final folder in ['test', 'downloads']) {
      final directory = Directory(IO.joinPaths(IO.supportFolderPath, folder));
      if (directory.existsSync()) directory.deleteSync(recursive: true);
    }
    server.requests.clear();
    await launch();
  });

  tearDown(() => container.dispose());

  test('downloads, installs, then deletes', () async {
    final download = item(['fast.zip']);
    await manager().start(download);
    await untilStatus(download.id, DownloadStatus.installed);
    expect(isOnDisk(), isTrue);

    await until(() => archives().isEmpty, 'archive removed');
    expect(SharedPreferencesService.getInstalled(), [download]);

    // up to date: nothing to do
    await manager().start(download);
    expect(server.requests, hasLength(1));

    await manager().delete(download.id);
    expect(isOnDisk(), isFalse);
    expect(stateOf(download.id).status, DownloadStatus.none);
    expect(SharedPreferencesService.getInstalled(), isEmpty);
  });

  test('uses the next host for missing and damaged files', () async {
    final download = item(['missing.zip', 'damaged.zip', 'fast.zip']);
    await manager().start(download);
    await untilStatus(download.id, DownloadStatus.installed);
    expect(
      server.requests.map((e) => e.path),
      ['/missing.zip', '/damaged.zip', '/fast.zip'],
    );
  });

  test('fails with a reason, and can be retried', () async {
    final download = item(['flaky.zip']);
    server.isFlakyDown = true;
    await manager().start(download);
    await untilStatus(download.id, DownloadStatus.failed);
    expect(stateOf(download.id).error, DownloadError.server);

    server.isFlakyDown = false;
    await manager().start(download);
    await untilStatus(download.id, DownloadStatus.installed);
  });

  test('pauses, survives a restart and continues where it was', () async {
    final download = item(['slow.zip']);
    await manager().start(download);
    await until(() => stateOf(download.id).progress > 0.2, 'progress');
    await manager().pause(download.id);
    await untilStatus(download.id, DownloadStatus.paused);
    final progress = stateOf(download.id).progress;

    await FileDownloader().database.allRecords();
    container.dispose();
    await launch();
    expect(stateOf(download.id).status, DownloadStatus.paused);
    expect(stateOf(download.id).progress, closeTo(progress, 0.2));

    await manager().resume(download.id);
    await untilStatus(download.id, DownloadStatus.installed);
    expect(server.requests, hasLength(2));
    expect(server.requests.last.start, greaterThan(0));
  });

  test('a lost connection continues by itself', () async {
    final download = item(['drops-once.zip']);
    await manager().start(download);
    await untilStatus(download.id, DownloadStatus.installed);
    expect(server.requests.length, greaterThan(1));
    expect(server.requests.last.start, greaterThan(0));
  });

  test('a longer outage does not lose progress', () async {
    final download = item(['outage.zip']);
    await manager().start(download);
    await untilStatus(download.id, DownloadStatus.installed);
    // dropped, refused twice, then the rest
    expect(server.requests, hasLength(4));
    expect(server.requests.last.start, greaterThan(0));
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('installs what finished while the app was closed', () async {
    final download = item(['fast.zip']);
    final task = DownloadTask(
      url: download.urls.first,
      filename: download.archiveName,
      directory: 'downloads',
      baseDirectory: BaseDirectory.applicationSupport,
      group: 'downloads',
      metaData: download.encode(),
    );
    File(await task.filePath())
      ..createSync(recursive: true)
      ..writeAsBytesSync(server.bytes);
    await FileDownloader().database.updateRecord(
          TaskRecord(task, TaskStatus.complete, 1, server.bytes.length),
        );

    container.dispose();
    await launch();
    await untilStatus(download.id, DownloadStatus.installed);
    expect(isOnDisk(), isTrue);
    expect(server.requests, isEmpty);
  });

  test('cancel leaves nothing, and allows starting again', () async {
    final download = item(['slow.zip']);
    await manager().start(download);
    await until(() => stateOf(download.id).progress > 0.1, 'progress');
    await manager().cancel(download.id);
    expect(stateOf(download.id).status, DownloadStatus.none);

    await manager().start(download);
    await untilStatus(download.id, DownloadStatus.installed);
    expect(isOnDisk(), isTrue);
  });

  test('the installed version stays usable while updating', () async {
    final old = item(['fast.zip']);
    await manager().start(old);
    await untilStatus(old.id, DownloadStatus.installed);

    final update = item(['missing.zip'], id: old.id, version: 2);
    await manager().start(update);
    await untilStatus(old.id, DownloadStatus.failed);
    expect(stateOf(old.id).installed?.version, 1);
    expect(isOnDisk(), isTrue);

    await manager().cancel(old.id);
    expect(stateOf(old.id).status, DownloadStatus.installed);
  });

  test('several at once, tapped twice', () async {
    final downloads = [
      for (var i = 0; i < 5; i++)
        Download(
          id: 'many$i',
          title: 'many$i',
          urls: [server.url('fast.zip')],
          path: 'test/many$i/content',
          sha256: server.sha256,
        ),
    ];
    for (final download in [...downloads, ...downloads]) {
      manager().start(download);
    }
    for (final download in downloads) {
      await untilStatus(download.id, DownloadStatus.installed);
    }
    expect(server.requests, hasLength(5));
    await until(
      () => SharedPreferencesService.getInstalled().length == 5,
      'all saved',
    );
  });
}

/// Serves one zip in several unfriendly ways.
class _Server {
  _Server(this._server, this.bytes);

  static Future<_Server> start() async {
    final random = Random(1);
    final page = Uint8List.fromList(
      List.generate(6 << 20, (_) => random.nextInt(256)),
    );
    final zip = ZipEncoder().encodeBytes(
      Archive()..add(ArchiveFile.bytes('content/1.jpg', page)),
    );
    final http = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final server = _Server(http, zip);
    http.listen(server._handle);
    return server;
  }

  final HttpServer _server;
  final Uint8List bytes;
  final requests = <({String path, int start})>[];
  bool isFlakyDown = false;

  late final sha256 = crypto.sha256.convert(bytes).toString();

  String url(String path) => 'http://localhost:${_server.port}/$path';

  Future<void> _handle(HttpRequest request) async {
    final path = request.uri.path;
    final range = request.headers.value('range');
    final start = range == null
        ? 0
        : int.parse(RegExp(r'bytes=(\d+)-').firstMatch(range)!.group(1)!);
    requests.add((path: path, start: start));

    final response = request.response;
    if (path == '/missing.zip' || path == '/flaky.zip' && isFlakyDown) {
      response.statusCode = HttpStatus.notFound;
      return response.close();
    }

    final body = Uint8List.sublistView(bytes, start);
    response.headers
      ..set('accept-ranges', 'bytes')
      ..set('etag', '"v1"')
      ..contentLength = body.length;
    if (range != null) {
      response.statusCode = HttpStatus.partialContent;
      response.headers.set(
        'content-range',
        'bytes $start-${bytes.length - 1}/${bytes.length}',
      );
    }

    try {
      if (path == '/damaged.zip') {
        response.add(Uint8List(body.length));
      } else if (path == '/outage.zip' &&
          (requests.length == 2 || requests.length == 3)) {
        (await response.detachSocket(writeHeaders: false)).destroy();
        return;
      } else if ((path == '/drops-once.zip' || path == '/outage.zip') &&
          start == 0) {
        final socket = await response.detachSocket();
        socket.add(Uint8List.sublistView(body, 0, 3 << 20));
        await socket.flush();
        await Future<void>.delayed(const Duration(milliseconds: 500));
        socket.destroy();
        return;
      } else if (path == '/slow.zip') {
        const chunk = 128 << 10;
        for (var i = 0; i < body.length; i += chunk) {
          response.add(
            Uint8List.sublistView(body, i, min(i + chunk, body.length)),
          );
          await response.flush();
          await Future<void>.delayed(const Duration(milliseconds: 60));
        }
      } else {
        response.add(body);
      }
      await response.close();
    } catch (_) {
      // the client left
    }
  }
}
