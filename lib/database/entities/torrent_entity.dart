import 'package:bytehaul/models/download_task.dart';
import 'package:isar_community/isar.dart';

part 'torrent_entity.g.dart';

@collection
class TorrentEntity {
  Id? id;
  final DateTime createAt;
  final String url;
  int tid;
  @enumerated
  final TaskKind kind;
  String name;
  String savePath;
  double progress;
  int totalDone;
  int totalWanted;
  bool isFinished;
  DateTime updatedAt;

  TorrentEntity({
    required this.createAt,
    required this.kind,
    required this.url,
    required this.tid,
    this.name = '',
    this.savePath = '',
    this.progress = 0,
    this.totalDone = 0,
    this.totalWanted = 0,
    this.isFinished = false,
  }) : updatedAt = createAt;
}
