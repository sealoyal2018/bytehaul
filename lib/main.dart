import 'dart:io';

import 'package:bytehaul/core/injection.dart';
import 'package:bytehaul/theme/dart_theme.dart';
import 'package:bytehaul/theme/light_theme.dart';
import 'package:bytehaul/views/home/home_view.dart';
import 'package:flutter/material.dart';
import 'package:libtorrent_flutter/libtorrent_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LibtorrentFlutter.init(
    defaultSavePath:
        '${Directory.current.path}${Platform.pathSeparator}downloads',
    fetchTrackers: true,
    pollInterval: const Duration(milliseconds: 200),
  );

  await Injection.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: appLightTheme,
      darkTheme: appDarkTheme,
      themeMode: ThemeMode.light,
      home: const HomeView(title: 'Flutter Demo Home Page'),
    );
  }
}
