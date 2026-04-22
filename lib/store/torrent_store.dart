import 'package:flutter/foundation.dart';
import 'package:libtorrent_flutter/libtorrent_flutter.dart';

class TorrentStore {
  final _engine = LibtorrentFlutter.instance;
  void initialized() {
    _engine.torrentUpdates.listen((map) {
      final torrents = map.values;
      for (final t in torrents) {
        debugPrint(
          "name:${t.name},label:${t.state.label}, name: ${t.state.name},isActive: ${t.state.isActive},progress:${t.progress},downloadRate:${t.downloadRate},uploadRate:${t.uploadRate},numPeers:${t.numPeers},numSeeds:${t.numSeeds},hasMetadata:${t.hasMetadata}, totalDone:${t.totalDone}, totalWanted: ${t.totalWanted}",
        );
      }
    });
  }

  void addMagnet(String url) {
    _engine.addMagnet(url);
  }
}
