import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:background_downloader/background_downloader.dart';
import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:quran_app/debug/logger.dart';
import 'package:quran_app/features/downloads/download.dart';
import 'package:quran_app/features/downloads/download_installer.dart';
import 'package:quran_app/i18n/strings.g.dart';
import 'package:quran_app/providers/quran_db_provider.dart';
import 'package:quran_app/providers/shared_preferences_provider.dart';
import 'package:quran_app/utils/io.dart';

/// Downloads and installs anything described by a [Download].
///
/// ```dart
/// final downloads = ref.read(downloadsProvider.notifier);
/// downloads.start(download);
/// downloads.pause(id); // or resume, cancel, delete
///
/// final state = ref.watch(downloadProvider(id));
/// ```
///
/// The system does the transfer, so it goes on while the app is in the
/// background and shows a notification. Whatever was going on when the app was
/// closed is picked up again by [init].
final downloadsProvider =
    NotifierProvider<DownloadManager, Map<String, DownloadState>>(
  DownloadManager.new,
);

/// The state of a single download.
final downloadProvider = Provider.family<DownloadState, String>((ref, id) {
  return ref.watch(downloadsProvider.select((all) => all[id])) ??
      const DownloadState();
});

class DownloadManager extends Notifier<Map<String, DownloadState>> {
  static const _group = 'downloads';
  static const _folder = 'downloads';

  final _downloader = FileDownloader();

  /// The latest attempt for each download. Updates from older ones are ignored.
  final _tasks = <String, DownloadTask>{};

  /// Failed downloads that can go on from where they stopped.
  final _resumable = <String>{};

  static bool get _isDesktop =>
      Platform.isMacOS || Platform.isWindows || Platform.isLinux;

  @override
  Map<String, DownloadState> build() => {
        for (final download in SharedPreferencesService.getInstalled())
          if (FileSystemEntity.typeSync(_targetPath(download)) !=
              FileSystemEntityType.notFound)
            download.id: DownloadState(
              status: DownloadStatus.installed,
              installed: download,
            ),
      };

  /// Restores unfinished downloads. Call once, before the first frame.
  Future<void> init() async {
    try {
      _downloader.registerCallbacks(
        group: _group,
        taskStatusCallback: _onStatus,
        taskProgressCallback: _onProgress,
      );
      await _configure();

      final records = await _downloader.database.allRecords(group: _group);
      final finished = _restore(records);

      await _downloader.start(doRescheduleKilledTasks: false);
      finished.forEach(_install);

      await _resumeAfterExit();

      // The system needs a moment to report what it still has.
      Timer(const Duration(seconds: 5), _restartKilled);
    } catch (e, st) {
      // The app must open even if downloads can't
      logger.error('Could not restore downloads: $e', stackTrace: st);
    }

    AppLifecycleListener(
      onResume: _downloader.resumeFromBackground,
      onExitRequested: () async {
        if (_isDesktop) await _pauseForExit();
        return AppExitResponse.exit;
      },
    );
  }

  /// Starts [download]. Does nothing if it is in progress or up to date.
  Future<void> start(Download download) async {
    final current = _stateOf(download.id);
    if (current.status.isActive) return;
    if (current.status == DownloadStatus.failed &&
        _downloadOf(download.id) == download) {
      return resume(download.id);
    }
    if ((current.installed?.version ?? 0) >= download.version) return;

    _update(download.id, DownloadStatus.queued, progress: 0);
    await _askForNotifications();
    // canceled while the permission dialog was open
    if (_stateOf(download.id).status != DownloadStatus.queued) return;
    await _enqueue(download, download.urls.first);
  }

  Future<void> pause(String id) async {
    final task = _tasks[id];
    if (task != null) await _downloader.pause(task);
  }

  /// Continues a paused download, or retries a failed one.
  Future<void> resume(String id) async {
    final task = _tasks[id];
    final download = _downloadOf(id);
    final status = _stateOf(id).status;
    if (task == null || download == null) return;
    if (status != DownloadStatus.paused && status != DownloadStatus.failed) {
      return;
    }

    final canResume = _resumable.remove(id) || status == DownloadStatus.paused;
    _update(id, DownloadStatus.queued);

    if (File(_archivePath(download)).existsSync()) return _install(download);
    if (canResume && await _downloader.resume(task)) return;
    await _enqueue(download, download.urls.first);
  }

  /// Stops a download and forgets it. An installed version is kept.
  Future<void> cancel(String id) async {
    if (_stateOf(id).status == DownloadStatus.installing) return;

    final task = _tasks.remove(id);
    _resumable.remove(id);
    _settle(id);
    if (task == null) return;

    await _downloader.cancelTaskWithId(task.taskId);
    await _cleanUp(task);
  }

  /// Removes an installed download from the device.
  Future<void> delete(String id) async {
    if (_stateOf(id).status == DownloadStatus.installing) return;
    await cancel(id);

    final installed = _stateOf(id).installed;
    if (installed == null) return;

    // Forget it first, so a crash can't leave a broken item marked installed
    state = {...state}..remove(id);
    _saveInstalled();

    final path = _targetPath(installed);
    await QuranDBService.close(path);
    try {
      deletePath(path);
    } on FileSystemException catch (e, st) {
      logger.error('Could not delete $path: $e', stackTrace: st);
    }
  }

  // ---- transfer ----

  Future<void> _enqueue(Download download, String url) async {
    final previous = _tasks[download.id];
    final task = DownloadTask(
      url: url,
      filename: download.archiveName,
      directory: _folder,
      baseDirectory: BaseDirectory.applicationSupport,
      group: _group,
      updates: Updates.statusAndProgress,
      retries: 5,
      allowPause: true,
      displayName: download.title,
      metaData: download.encode(),
      transferHints: {
        TransferHint.userInitiated,
        TransferHint.largeFile,
        TransferHint.unreliableNetwork,
      },
    );
    _tasks[download.id] = task;
    _configureNotifications();

    if (previous != null) await _cleanUp(previous);
    // canceled while cleaning up
    if (_tasks[download.id] != task) return;

    if (!await _downloader.enqueue(task)) {
      _fail(download.id, DownloadError.server);
    }
  }

  void _onStatus(TaskStatusUpdate update) {
    final download = Download.decode(update.task.metaData);
    final id = download.id;
    if (_tasks[id]?.taskId != update.task.taskId) return;
    logger.fine('$id: ${update.status.name} ${update.exception ?? ''}');

    switch (update.status) {
      case TaskStatus.enqueued:
        _update(id, DownloadStatus.queued);
      case TaskStatus.running:
        _update(id, DownloadStatus.running);
      case TaskStatus.waitingToRetry:
        _update(id, DownloadStatus.retrying);
      case TaskStatus.paused:
        _update(id, DownloadStatus.paused);
      case TaskStatus.complete:
        _install(download);
      case TaskStatus.canceled:
        // canceled from the notification
        _tasks.remove(id);
        _settle(id);
        _cleanUp(update.task);
      case TaskStatus.failed:
      case TaskStatus.notFound:
        _onFailed(download, update);
    }
  }

  void _onProgress(TaskProgressUpdate update) {
    final id = Download.decode(update.task.metaData).id;
    // negative values stand for statuses, handled above
    if (_tasks[id]?.taskId != update.task.taskId || update.progress < 0) return;

    final status = _stateOf(id).status;
    if (status.isActive) _update(id, status, progress: update.progress);
  }

  void _onFailed(Download download, TaskStatusUpdate update) {
    final exception = update.exception;
    logger.error('${download.id} failed: $exception (${update.task.url})');

    // Android also reports a missing connection as a file system error, so only
    // the message tells them apart: "Insufficient space", "No space left"
    if (exception?.description.toLowerCase().contains('space') ?? false) {
      return _fail(download.id, DownloadError.storage);
    }

    // Lost the connection midway: keep what we have and let the user resume
    // instead of starting over from another host.
    final isServerError = update.status == TaskStatus.notFound ||
        exception is TaskHttpException ||
        exception is TaskResumeException ||
        (exception?.description.contains('resume') ?? false);
    if (!isServerError && _stateOf(download.id).progress > 0) {
      _resumable.add(download.id);
      return _fail(download.id, DownloadError.network);
    }

    _tryNextUrl(
      download,
      update.task.url,
      orElse: isServerError ? DownloadError.server : DownloadError.network,
    );
  }

  void _tryNextUrl(
    Download download,
    String failedUrl, {
    required DownloadError orElse,
  }) {
    final next = download.urls.indexOf(failedUrl) + 1;
    if (next > 0 && next < download.urls.length) {
      _update(download.id, DownloadStatus.queued, progress: 0);
      _enqueue(download, download.urls[next]);
    } else {
      _fail(download.id, orElse);
    }
  }

  // ---- install ----

  Future<void> _install(Download download) async {
    final id = download.id;
    final task = _tasks[id];
    if (task == null || _stateOf(id).status == DownloadStatus.installing) {
      return;
    }
    _update(id, DownloadStatus.installing, progress: 1);

    final target = _targetPath(download);
    try {
      await QuranDBService.close(target);
      await installArchive(
        archivePath: _archivePath(download),
        targetPath: target,
        sha256: download.sha256,
        unzip: download.unzip,
      );
    } on DownloadException catch (e, st) {
      logger.error('Could not install $id: $e', stackTrace: st);
      // Keep the archive if only space is missing: retrying needs no download
      if (e.error == DownloadError.corrupted) {
        _deleteArchive(download);
        return _tryNextUrl(download, task.url, orElse: e.error);
      }
      return _fail(id, e.error);
    }

    _tasks.remove(id);
    _set(
      id,
      DownloadState(status: DownloadStatus.installed, installed: download),
    );
    // Must be saved before the archive goes, so a crash only repeats the work
    await _saveInstalled();
    await _cleanUp(task);
  }

  // ---- restore ----

  /// Rebuilds the state from the last run, and returns the downloads that
  /// finished but were not installed.
  List<Download> _restore(List<TaskRecord> records) {
    final finished = <Download>[];
    records.sort((a, b) => a.task.creationTime.compareTo(b.task.creationTime));

    for (final record in records) {
      final task = record.task;
      if (task is! DownloadTask) continue;
      final download = Download.decode(task.metaData);
      final id = download.id;
      final hasArchive = File(_archivePath(download)).existsSync();

      final status = switch (record.status) {
        TaskStatus.enqueued => DownloadStatus.queued,
        TaskStatus.running => DownloadStatus.running,
        TaskStatus.waitingToRetry => DownloadStatus.retrying,
        TaskStatus.paused => DownloadStatus.paused,
        TaskStatus.failed || TaskStatus.notFound => DownloadStatus.failed,
        TaskStatus.complete when hasArchive => DownloadStatus.queued,
        TaskStatus.complete || TaskStatus.canceled => null,
      };
      if (status == null) {
        _downloader.database.deleteRecordWithId(task.taskId);
        continue;
      }

      _tasks[id] = task;
      final progress = record.progress.clamp(0.0, 1.0);
      if (status == DownloadStatus.failed) {
        if (record.exception is! TaskHttpException) _resumable.add(id);
        _fail(id, DownloadError.network);
      } else {
        _update(id, status, progress: progress);
      }
      if (record.status == TaskStatus.complete) finished.add(download);
    }
    return finished;
  }

  /// Restarts downloads the system dropped, e.g. when the user swiped the app
  /// away.
  Future<void> _restartKilled() async {
    try {
      final (_, failed) = await _downloader.rescheduleKilledTasks();
      for (final task in failed) {
        final id = Download.decode(task.metaData).id;
        if (_tasks[id]?.taskId == task.taskId) {
          _fail(id, DownloadError.network);
        }
      }
    } catch (e, st) {
      logger.error('Could not restart downloads: $e', stackTrace: st);
    }
  }

  /// Desktop downloads end with the app, so pause them to keep their progress.
  Future<void> _pauseForExit() async {
    final ids = [
      for (final MapEntry(:key, :value) in state.entries)
        if (value.status == DownloadStatus.running) key,
    ];
    if (ids.isEmpty) return;

    SharedPreferencesService.setResumeOnLaunch(ids);
    await Future.wait(ids.map(pause));

    final deadline = DateTime.now().add(const Duration(seconds: 2));
    while (ids.any((id) => _stateOf(id).status == DownloadStatus.running) &&
        DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    // reading waits for pending writes
    await _downloader.database.allRecords(group: _group);
  }

  Future<void> _resumeAfterExit() async {
    final ids = SharedPreferencesService.getResumeOnLaunch();
    SharedPreferencesService.setResumeOnLaunch([]);
    for (final id in ids) {
      if (_stateOf(id).status == DownloadStatus.paused) await resume(id);
    }
  }

  // ---- setup ----

  Future<void> _configure() async {
    await _downloader.configure(
      globalConfig: (Config.holdingQueue, (3, null, null)),
      androidConfig: [
        // Android 14+ uses user-initiated jobs instead of this
        (Config.runInForeground, Config.always),
        // MB left after the download, for unpacking it
        (Config.checkAvailableSpace, 300),
      ],
      iOSConfig: [
        (Config.checkAvailableSpace, 300),
        (Config.excludeFromCloudBackup, Config.always),
        (
          Config.localize,
          {'Cancel': t.cancel, 'Pause': t.pause, 'Resume': t.resume},
        ),
      ],
    );
    _configureNotifications();
  }

  /// Called before every download, to follow the app's language.
  void _configureNotifications() {
    _downloader.configureNotificationForGroup(
      _group,
      running: TaskNotification(
        '{displayName}',
        // iOS doesn't update notifications, so it can't show the progress
        Platform.isIOS ? t.downloading : '{progress} • {networkSpeed}',
      ),
      paused: TaskNotification('{displayName}', t.downloadPaused),
      complete: TaskNotification('{displayName}', t.downloadFinished),
      error: TaskNotification('{displayName}', t.downloadingErrorMessage),
      progressBar: true,
    );
  }

  /// Downloads work without the permission too, only without notifications.
  Future<void> _askForNotifications() async {
    if (_isDesktop) return;
    try {
      const type = PermissionType.notifications;
      final permissions = _downloader.permissions;
      if (await permissions.status(type) != PermissionStatus.granted) {
        await permissions.request(type);
      }
    } catch (e, st) {
      logger.error('Could not ask for notifications: $e', stackTrace: st);
    }
  }

  // ---- helpers ----

  DownloadState _stateOf(String id) => state[id] ?? const DownloadState();

  Download? _downloadOf(String id) {
    final task = _tasks[id];
    return task == null ? null : Download.decode(task.metaData);
  }

  void _set(String id, DownloadState value) => state = {...state, id: value};

  void _update(String id, DownloadStatus status, {double? progress}) {
    final current = _stateOf(id);
    _set(
      id,
      DownloadState(
        status: status,
        progress: progress ?? current.progress,
        installed: current.installed,
      ),
    );
  }

  void _fail(String id, DownloadError error) {
    final current = _stateOf(id);
    _set(
      id,
      DownloadState(
        status: DownloadStatus.failed,
        progress: current.progress,
        error: error,
        installed: current.installed,
      ),
    );
  }

  /// Goes back to what is on the device.
  void _settle(String id) {
    final installed = _stateOf(id).installed;
    if (installed == null) {
      state = {...state}..remove(id);
    } else {
      _set(
        id,
        DownloadState(status: DownloadStatus.installed, installed: installed),
      );
    }
  }

  Future<void> _saveInstalled() {
    return SharedPreferencesService.setInstalled([
      for (final value in state.values) ?value.installed,
    ]);
  }

  /// Removes the traces of a finished attempt.
  Future<void> _cleanUp(Task task) async {
    _deleteArchive(Download.decode(task.metaData));
    await _downloader.database.deleteRecordWithId(task.taskId);
  }

  void _deleteArchive(Download download) {
    try {
      deletePath(_archivePath(download));
    } on FileSystemException catch (e, st) {
      logger.error('Could not delete the archive: $e', stackTrace: st);
    }
  }

  String _archivePath(Download download) =>
      IO.joinPaths(IO.supportFolderPath, _folder, download.archiveName);

  String _targetPath(Download download) =>
      IO.joinPaths(IO.supportFolderPath, download.path);
}
