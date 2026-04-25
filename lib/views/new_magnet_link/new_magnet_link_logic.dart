import 'package:bytehaul/store/torrent_store.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get_it/get_it.dart';
import 'package:signals_flutter/signals_flutter.dart';

class NewMagnetLinkLogic {
  final _store = GetIt.I<TorrentStore>();
  final link = Signal<String?>(null);

  void setLink(String str) {
    link.set(str);
  }

  void cancelHandle() async {
    await SmartDialog.dismiss(result: false);
  }

  void confirmHandle() async {
    if (link.value == null) {
      await SmartDialog.showToast('请填写Magnet链接');
      return;
    }
    await _store.addMagnet(link.value!);
    await SmartDialog.dismiss(result: true);
  }
}
