import 'package:bytehaul/store/torrent_store.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get_it/get_it.dart';
import 'package:signals_flutter/signals_flutter.dart';

class NewTorrentTaskLogic {
  final _store = GetIt.I<TorrentStore>();
  final torrentPath = Signal<String?>(null);

  void setTorrentPath(String str) {
    torrentPath.set(str);
  }

  void cancelHandle() async {
    await SmartDialog.dismiss(result: false);
  }

  void confirmHandle() async {
    if (torrentPath.value == null) {
      await SmartDialog.showToast('请选择Torrent文件');
      return;
    }

    // _store.addMagnet(url)
    await SmartDialog.dismiss(result: true);
  }
}
