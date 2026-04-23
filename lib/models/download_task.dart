import 'package:signals_flutter/signals_core.dart';

class DownloadTask {
  final id = Signal<int>(0);
  final url = Signal<String>('');
  final savePath = Signal<String>('');
  final fileName = Signal<String>('');
  final downlaodedBytes = Signal<int>(0);
  final totalBytes = Signal<int?>(null);
  final speedBytesPerSecond = Signal<int>(0);
  final peerNumbers = Signal<int>(0);
  final createdAt = Signal<DateTime>(DateTime.now());
  final updatedAt = Signal<DateTime>(DateTime.now());
  final error = Signal<String?>(null);
  final status = Signal<DownloadStatus>(DownloadStatus.pending);
  final kind = Signal<TaskKind>(TaskKind.torrent);

  Computed<double> get progress => Computed(() {
    if (totalBytes.value == null || totalBytes.value == 0) return 0.0;
    return downlaodedBytes.value / totalBytes.value!;
  });

  Computed<bool> get isCompleted => Computed(
    () =>
        status.value == DownloadStatus.completed ||
        status.value == DownloadStatus.cancelled ||
        status.value == DownloadStatus.failed,
  );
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
