import 'package:bytehaul/models/download_task.dart';
import 'package:flutter/foundation.dart';
import 'package:libtorrent_flutter/libtorrent_flutter.dart';
import 'package:signals_flutter/signals_flutter.dart';

class TorrentStore {
  final downloadTasks = ListSignal<DownloadTask>([]);
  final _engine = LibtorrentFlutter.instance;
  void initialized() {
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
              downloadTask.downlaodedBytes.value = 0;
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
  }

  void addMagnet(String url) {
    final id = _engine.addMagnet(url);
    final newDownloadTask = DownloadTask();
    newDownloadTask.id.value = id;
    newDownloadTask.createdAt.value = DateTime.now();
    newDownloadTask.kind.value = TaskKind.magnet;
    newDownloadTask.url.value = url;
    newDownloadTask.fileName.value = "正在获取元数据...";
    newDownloadTask.status.value = DownloadStatus.pending;
    downloadTasks.add(newDownloadTask);
  }

  void addTorrent(String filePath) {
    final id = _engine.addTorrentFile(filePath);
    final newDownloadTask = DownloadTask();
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
  }
}
