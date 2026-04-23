import 'package:bytehaul/store/torrent_store.dart';
import 'package:bytehaul/views/home/home_logic.dart';
import 'package:bytehaul/views/new_magnet_link/new_magnet_link_logic.dart';
import 'package:bytehaul/views/new_torrent_task/new_torrent_task_logic.dart';
import 'package:get_it/get_it.dart';

class Injection {
  Injection._();

  static Future<void> ensureInitialized() async {
    final store = TorrentStore();
    store.initialized();
    GetIt.instance.registerSingleton(store);
    GetIt.instance.registerFactory(() => NewMagnetLinkLogic());
    GetIt.instance.registerFactory(() => NewTorrentTaskLogic());
    GetIt.instance.registerSingleton<HomeLogic>(HomeLogic());
  }
}
