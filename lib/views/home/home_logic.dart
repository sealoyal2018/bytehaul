import 'package:bytehaul/store/torrent_store.dart';
import 'package:bytehaul/views/new_magnet_link/new_magnet_link_view.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get_it/get_it.dart';
import 'package:signals_flutter/signals_core.dart';
import 'package:window_manager/window_manager.dart';

class HomeLogic with WindowListener {
  final count = Signal(0);
  final torrentStore = GetIt.I<TorrentStore>();
  final selectedRowIndex = Signal<int?>(null);

  Future<void> initState() async {
    windowManager.addListener(this);
    await windowManager.setPreventClose(true);
  }

  Future<void> onDispose() async {
    windowManager.removeListener(this);
  }

  @override
  void onWindowClose() async {
    bool isPreventClose = await windowManager.isPreventClose();
    if (isPreventClose) {
      await torrentStore.onSave();
      await windowManager.destroy();
    }
  }

  void incrementCounter() {
    final url =
        'magnet:?xt=urn:btih:44dfb2e7f2f0a044021e28bf2ed3a52b353e7343&dn=FC2-PPV-4880505&tr=http://004430D2:D29unce&tr=http://0123456789nonexistent.com/announce&tr=https://sparkle.ghostchu-services.top/announce&tr=http://tracker2.dler.org/announce&tr=http://tracker.dler.org:6969/announce&tr=http://tracker3.dler.org:2710/announce&tr=https://tracker1.520.jp/announce&tr=http://95.217.167.10:6969/announce&tr=http://207.241.226.111:6969/announce&tr=http://tracker1.itzmx.com:8080/announce&tr=http://tracker.dler.com:6969/announce&tr=https://tracker.bt4g.com/announce&tr=https://tracker.ghostchu-services.top/announce&tr=http://tracker.ghostchu-services.top/announce&tr=http://tracker.qu.ax:6969/announce&tr=http://tracker.renfei.net:8080/announce&tr=http://tracker.tritan.gg:8080/announce&tr=http://tracker.waaa.moe:6969/announce&tr=http://aboutbeautifulgallopinghorsesinthegreenpasture.online/announce&tr=http://bt.rer.lol:2710/announce&tr=http://bt1.archive.org:6969/announce&tr=http://bt1.xxxxbt.cc:6969/announce&tr=http://bt2.archive.org:6969/announce&tr=http://bughome.de:2832/announce&tr=http://buny.uk:6969/announce&tr=http://connect.swifte.space:2710/announce&tr=https://tracker.moeblog.cn/announce&tr=httpD1:E29er.pmman.tech/announce';
    torrentStore.addMagnet(url);
    count.value = count.value + 1;
  }

  void newTorrentHandle() async {
    // await SmartDialog.show(
    //   clickMaskDismiss: false,
    //   builder: (context) => NewTorrentTaskView(),
    // );

    final picker = await FilePicker.pickFiles(
      dialogTitle: "选择种子文件",
      type: FileType.custom,
      allowMultiple: false,
      allowedExtensions: ["torrent"],
    );
    if (picker == null) {
      return;
    }
    final path = picker.paths.firstOrNull;
    if (path != null) {
      torrentStore.addTorrent(path);
    }
  }

  void newMangetLinkHandle() async {
    await SmartDialog.show(
      clickMaskDismiss: false,
      builder: (context) => NewMagnetLinkView(),
    );
  }

  void resume(int id) {
    torrentStore.resume(id);
  }

  void pause(int id) {
    torrentStore.pause(id);
  }

  void remove(int id) {
    torrentStore.remove(id);
  }

  void start(int id) async {
    await torrentStore.startTask(id);
  }
}
