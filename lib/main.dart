import 'dart:io';

import 'package:bytehaul/core/app_color.dart';
import 'package:bytehaul/core/injection.dart';
import 'package:bytehaul/theme/dart_theme.dart';
import 'package:bytehaul/theme/light_theme.dart';
import 'package:bytehaul/views/home/home_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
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
      title: '字节搬运',
      themeMode: ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.light(
          primary: AppLightColor.activeBeginColor,
          onPrimary: AppLightColor.onBackgroundColor,
          primaryContainer: AppLightColor.inactiveProgressColor,
          onPrimaryContainer: Color(0xFF646A71),

          secondary: AppLightColor.activeProgressColor,
          onSecondary: AppLightColor.onBackgroundColor,

          tertiary: Color(0xFF646A71),
          onTertiary: AppLightColor.secondTextColor,

          error: AppLightColor.cancelTextColor.withOpacity(0.8),
          onError: AppLightColor.onBackgroundColor,

          surface: AppLightColor.onBackgroundColor,
          onSurface: Color(0xFF646A71),

          tertiaryContainer: AppLightColor.inactiveProgressColor,
          onTertiaryContainer: AppLightColor.secondTextColor,
          onTertiaryFixed: AppLightColor.secondTextColor.withOpacity(0.3),
          tertiaryFixed: AppLightColor.secondTextColor.withOpacity(0.3),

          scrim: AppLightColor.successColor.withOpacity(0.8),
        ),
        // scaffoldBackgroundColor: Color(0xFFF5ECE3),
        fontFamily: "MiSans",
        dividerColor: Color(0xFF646A71),
        dividerTheme: DividerThemeData(color: Color(0xFFE3E6EB)),
        progressIndicatorTheme: ProgressIndicatorThemeData(
          color: AppLightColor.activeProgressColor,
          linearTrackColor: AppLightColor.inactiveProgressColor,
        ),
      ),
      home: const HomeView(title: 'Flutter Demo Home Page'),
      builder: FlutterSmartDialog.init(),
    );
  }
}
