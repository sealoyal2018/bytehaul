import 'package:bytehaul/store/torrent_store.dart';
import 'package:get_it/get_it.dart';

class Injection {
  Injection._();

  static Future<void> ensureInitialized() async {
    final store = TorrentStore();
    store.initialized();
    GetIt.instance.registerSingleton(store);
  }
}
