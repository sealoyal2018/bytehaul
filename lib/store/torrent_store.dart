import 'dart:async';
import 'dart:io';

import 'package:bytehaul/database/repositories/torrent_repository.dart';
import 'package:bytehaul/models/download_task.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:libtorrent_flutter/libtorrent_flutter.dart';
import 'package:signals_flutter/signals_flutter.dart';

class TorrentStore {
  final _repository = GetIt.I<TorrentRepository>();
  final downloadTasks = ListSignal<DownloadTask>([]);
  final _engine = LibtorrentFlutter.instance;
  final defaultSavePath = '${Directory.current.path}${Platform.pathSeparator}downloads';
  Future<void> initialized() async {
    _engine.torrentUpdates.listen((map) {
      final torrents = map.values;
      for (final t in torrents) {
        final downloadTask = downloadTasks
            .where((e) => e.id.value == t.id)
            .firstOrNull;
        if (downloadTask == null) {
          continue;
        }

        if (t.state == TorrentState.allocating) {
          if (t.totalDone == t.totalWanted) {
            batch(() {
              downloadTask.status.value = DownloadStatus.completed;
              downloadTask.downloadRate.value = 0;
              downloadTask.downlaodedBytes.value = t.totalDone;
              downloadTask.uploadRate.value = 0;
              downloadTask.updatedAt.value = DateTime.now();
            });
            _engine.removeTorrent(t.id);
            _engine.disposeTorrent(t.id);
          } else {
            downloadTask.downlaodedBytes.value = t.totalDone;
          }
          return;
        }

        if (t.state == TorrentState.finished) {
          if (t.isPaused) {
            batch(() {
              downloadTask.status.value = DownloadStatus.paused;
              downloadTask.downloadRate.value = 0;
              downloadTask.uploadRate.value = 0;
              downloadTask.updatedAt.value = DateTime.now();
            });
            return;
          }
          if (downloadTask.status.value == DownloadStatus.pending ||
              downloadTask.status.value == DownloadStatus.paused) {
            print("解析元数据完成,首次下载文件....");
            batch(() {
              downloadTask.status.value = DownloadStatus.downloading;
              downloadTask.fileName.value = t.name;
              downloadTask.totalBytes.value = t.totalWanted;
            });
          } else {
            print('持续下载文件.........');
            batch(() {
              downloadTask.downlaodedBytes.value = t.totalDone;
              downloadTask.downloadRate.value = t.downloadRate;
              downloadTask.uploadRate.value = t.uploadRate;
              downloadTask.peerNumbers.value = t.numPeers;
              downloadTask.updatedAt.value = DateTime.now();
            });
          }
        }

        if (t.state == TorrentState.error) {
          batch(() {
            downloadTask.error.value = t.errorMsg;
            downloadTask.updatedAt.value = DateTime.now();
            downloadTask.status.value = DownloadStatus.failed;
          });
          _engine.removeTorrent(t.id);
          _engine.disposeTorrent(t.id);
          return;
        }

        debugPrint(
          "name:${t.name},label:${t.state.label}, name: ${t.state.name},isActive: ${t.state.isActive},progress:${t.progress},downloadRate:${t.downloadRate},uploadRate:${t.uploadRate},numPeers:${t.numPeers},numSeeds:${t.numSeeds},hasMetadata:${t.hasMetadata}, totalDone:${t.totalDone}, totalWanted: ${t.totalWanted}",
        );
      }
    });

    final torrentEntities = await _repository.getAll();
    final tasks = torrentEntities.map((e) => DownloadTask.fromTorrentEntity(e));
    downloadTasks.addAll(tasks);
  }

  Future<void> startTask(int taskId) async {
    final task = downloadTasks.where((e) => e.id.value == taskId).firstOrNull;
    if (task == null) {
      return;
    }
    final savePath = task.savePath.value.isEmpty? defaultSavePath: task.savePath.value;
    if (task.kind.value == TaskKind.magnet) {
      final id = _engine.addMagnet(task.url.value, savePath);
      task.status.value = DownloadStatus.pending;
      task.id.value = id;
    }

    if (task.kind.value == TaskKind.torrent) {
      final id = _engine.addTorrentFile(task.url.value, savePath);
      task.id.value = id;
      task.status.value = DownloadStatus.pending;
    }
    await _repository.updateTid(task.id.value, task.id.value);
  }

  Future<void> addMagnet(String url) async {
    final id = _engine.addMagnet(url);
    final entityId = await _repository.add(id, url, TaskKind.magnet);
    final newDownloadTask = DownloadTask(entityId: entityId);
    newDownloadTask.id.value = id;
    newDownloadTask.createdAt.value = DateTime.now();
    newDownloadTask.kind.value = TaskKind.magnet;
    newDownloadTask.url.value = url;
    newDownloadTask.fileName.value = "正在获取元数据...";
    newDownloadTask.status.value = DownloadStatus.pending;
    downloadTasks.add(newDownloadTask);
  }

  Future<void> addTorrent(String filePath) async {
    final id = _engine.addTorrentFile(filePath);
    final entityId = await _repository.add(id, filePath, TaskKind.torrent);
    final newDownloadTask = DownloadTask(entityId: entityId);
    newDownloadTask.id.value = id;
    newDownloadTask.createdAt.value = DateTime.now();
    newDownloadTask.kind.value = TaskKind.torrent;
    newDownloadTask.url.value = filePath;
    newDownloadTask.fileName.value = "正在获取元数据...";
    newDownloadTask.status.value = DownloadStatus.pending;
    downloadTasks.add(newDownloadTask);
  }

  void resume(int id) {
    _engine.resumeTorrent(id);
  }

  void pause(int id) {
    _engine.pauseTorrent(id);
  }

  void remove(int id) {
    _engine.removeTorrent(id, deleteFiles: true);
    downloadTasks.removeWhere((e) => e.id.value == id);
    _repository.deleteById(id);
  }

  Future<void> onSave() async {
    for (final torrentId in _engine.torrents.keys) {
      _engine.pauseTorrent(torrentId);
    }
    final torrents = _engine.torrents.values.toList();
    if (torrents.isNotEmpty) {
      await _repository.saveAll(torrents);
    }
    await _engine.dispose();
  }
}
