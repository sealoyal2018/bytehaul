import 'package:bytehaul/database/entities/torrent_entity.dart';
import 'package:libtorrent_flutter/libtorrent_flutter.dart';
import 'package:signals_flutter/signals_core.dart';

class DownloadTask {
  final int entityId;
  final id = Signal<int>(0);
  final url = Signal<String>('');
  final savePath = Signal<String>('');
  final fileName = Signal<String>('');
  final downlaodedBytes = Signal<int>(0);
  final totalBytes = Signal<int>(0);
  final downloadRate = Signal<int>(0);
  final uploadRate = Signal<int>(0);
  final peerNumbers = Signal<int>(0);
  final createdAt = Signal<DateTime>(DateTime.now());
  final updatedAt = Signal<DateTime>(DateTime.now());
  final error = Signal<String?>(null);
  final status = Signal<DownloadStatus>(DownloadStatus.pending);
  final kind = Signal<TaskKind>(TaskKind.torrent);

  Computed<double> get progress => Computed(() {
    if (totalBytes.value == 0) return 0.0;
    return downlaodedBytes.value / totalBytes.value;
  });

  Computed<bool> get isCompleted => Computed(
    () =>
        status.value == DownloadStatus.completed ||
        status.value == DownloadStatus.cancelled ||
        status.value == DownloadStatus.failed,
  );

  DownloadTask({required this.entityId});

  factory DownloadTask.fromTorrentEntity(TorrentEntity entity) {
    DownloadTask downloadTask = DownloadTask(entityId: entity.id!);
    downloadTask.id.value = entity.tid;
    downloadTask.url.value = entity.url;
    downloadTask.savePath.value = entity.savePath;
    downloadTask.fileName.value = entity.name;
    downloadTask.downlaodedBytes.value = entity.totalDone;
    downloadTask.totalBytes.value = entity.totalWanted;
    downloadTask.uploadRate.value = 0;
    downloadTask.downloadRate.value = 0;
    downloadTask.peerNumbers.value = 0;
    downloadTask.createdAt.value = entity.createAt;
    downloadTask.updatedAt.value = entity.updatedAt;
    downloadTask.kind.value = entity.kind;
    downloadTask.status.value = entity.isFinished
        ? DownloadStatus.completed
        : DownloadStatus.cancelled;
    return downloadTask;
  }
}

enum DownloadStatus {
  pending,
  downloading,
  paused,
  completed,
  failed,
  cancelled,
}

enum TaskKind { torrent, magnet }
