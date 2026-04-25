import 'package:bytehaul/database/entities/torrent_entity.dart';
import 'package:bytehaul/models/download_task.dart';
import 'package:get_it/get_it.dart';
import 'package:isar_community/isar.dart';
import 'package:libtorrent_flutter/libtorrent_flutter.dart';

class TorrentRepository {
  final _db = GetIt.I<Isar>();

  /// 获取全部
  Future<List<TorrentEntity>> getAll() async {
    final torrents = await _db.torrentEntitys.where().findAll();
    if (torrents.isEmpty) {
      return [];
    }
    return torrents;
  }

  Future<void> updateTid(int id, int tid) async {
    final entity = await _db.torrentEntitys.filter().idEqualTo(id).findFirst();
    if (entity == null) {
      return;
    }
    entity.tid = tid;
    await _db.writeTxn(() async {
      await _db.torrentEntitys.put(entity);
    });
  }

  Future<void> saveAll(List<TorrentInfo> infos) async {
    final torrentIds = infos.map((e) => e.id).toList();
    final torrents = await _db.torrentEntitys.where().findAll();
    List<TorrentEntity> list = [];
    for (final torrent in torrents) {
      final info = infos.where((e) => e.id == torrent.tid).firstOrNull;
      if (info == null) {
        continue;
      }
      torrent.name = info.name;
      torrent.savePath = info.savePath;
      torrent.progress = info.progress;
      torrent.totalDone = info.totalDone;
      torrent.totalWanted = info.totalWanted;
      torrent.isFinished =
          info.totalDone > 0 && info.totalDone >= info.totalWanted
          ? true
          : false;
      torrent.updatedAt = DateTime.now();
      list.add(torrent);
    }

    if (list.isNotEmpty) {
      await _db.writeTxn(() async {
        await _db.torrentEntitys.putAll(list);
      });
    }
  }

  Future<void> deleteById(int id) async {
    await _db.writeTxn(() async {
      await _db.torrentEntitys.delete(id);
    });
  }

  Future<int> add(int id, String url, TaskKind kind) async {
    return await _db.writeTxn(() async {
      return await _db.torrentEntitys.put(
        TorrentEntity(tid: id, createAt: DateTime.now(), url: url, kind: kind),
      );
    });
  }
}
