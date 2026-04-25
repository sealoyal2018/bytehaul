import 'dart:io';

import 'package:bytehaul/core/app_color.dart';
import 'package:bytehaul/core/injection.dart';
import 'package:bytehaul/views/home/home_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:libtorrent_flutter/libtorrent_flutter.dart';
import 'package:window_manager/window_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();
  await LibtorrentFlutter.init(
    defaultSavePath:
        '${Directory.current.path}${Platform.pathSeparator}downloads',
    fetchTrackers: true,
    pollInterval: const Duration(milliseconds: 200),
  );

  await Injection.ensureInitialized();

  WindowOptions windowOptions = WindowOptions(
    size: Size(1100, 650),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
    minimumSize: Size(330, 180),
  );
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });
  runApp(const MyApp());
}

const fontFamily = "MiSans";

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '字节搬运师',
      themeMode: ThemeMode.light,
      showSemanticsDebugger: false,
      debugShowCheckedModeBanner: false,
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
        fontFamily: fontFamily,
        dividerColor: Color(0xFF646A71),
        dividerTheme: DividerThemeData(color: Color(0xFFE3E6EB)),
        progressIndicatorTheme: ProgressIndicatorThemeData(
          color: AppLightColor.activeProgressColor,
          linearTrackColor: AppLightColor.inactiveProgressColor,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.0),
            ),
            textStyle: TextStyle(
              color: Color(0xFF307AF9),
              fontFamily: fontFamily,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.0),
            ),
            side: BorderSide(color: Color(0xFFE1E4E9)),
            iconColor: Color(0xFF3A424A),
            textStyle: TextStyle(
              color: Color(0xFF3A424A),
              fontFamily: fontFamily,
            ),
          ),
        ),
      ),
      home: const HomeView(title: 'Flutter Demo Home Page'),
      builder: FlutterSmartDialog.init(),
    );
  }
}
