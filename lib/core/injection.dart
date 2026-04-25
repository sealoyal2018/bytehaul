import 'dart:io';

import 'package:bytehaul/database/entities/torrent_entity.dart';
import 'package:bytehaul/database/repositories/torrent_repository.dart';
import 'package:bytehaul/store/torrent_store.dart';
import 'package:bytehaul/views/home/home_logic.dart';
import 'package:bytehaul/views/new_magnet_link/new_magnet_link_logic.dart';
import 'package:bytehaul/views/new_torrent_task/new_torrent_task_logic.dart';
import 'package:get_it/get_it.dart';
import 'package:isar_community/isar.dart';

class Injection {
  Injection._();

  static Future<void> ensureInitialized() async {
    GetIt.instance.registerSingletonAsync<Isar>(() async {
      final dir = "${Directory.current.path}${Platform.pathSeparator}data";
      final d = Directory(dir);
      if (!await d.exists()) {
        await d.create(recursive: true);
      }
      final isar = await Isar.open([TorrentEntitySchema], directory: dir);
      return isar;
    });

    GetIt.instance.registerFactory<TorrentRepository>(
      () => TorrentRepository(),
    );

    GetIt.instance.registerSingletonWithDependencies<TorrentStore>(() {
      final store = TorrentStore();
      store.initialized();
      return store;
    }, dependsOn: [Isar]);

    // GetIt.instance.registerLazySingleton(
    //   () => TorrentStore(),
    //   onCreated: (s) async => await s.initialized(),
    //   dispose: (param) async => await param.onDispose(),
    // );
    // final store = TorrentStore();
    // store.initialized();
    // GetIt.instance.registerSingleton(store);
    GetIt.instance.registerFactory(() => NewMagnetLinkLogic());
    GetIt.instance.registerFactory(() => NewTorrentTaskLogic());
    GetIt.instance.registerLazySingleton<HomeLogic>(() => HomeLogic());

    await GetIt.instance.isReady<Isar>();
    await GetIt.instance.isReady<TorrentStore>();
  }
}
