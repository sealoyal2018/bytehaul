import 'package:bytehaul/models/download_task.dart';
import 'package:bytehaul/views/home/home_logic.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:signals_flutter/signals_flutter.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final logic = GetIt.I<HomeLogic>();
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Watch(
        (context) => ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          itemCount: logic.torrentStore.downloadTasks.value.length,
          itemBuilder: (context, i) {
            final task = logic.torrentStore.downloadTasks[i];
            return _buildTaskItem(context, task);
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: logic.incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTaskItem(BuildContext build, DownloadTask downloadTask) {
    final theme = Theme.of(context);
    return Container(
      margin: EdgeInsets.only(top: 10),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: BoxBorder.fromLTRB(
          left: BorderSide(width: 4, color: Color(0xFFCDC6B2)),
          top: BorderSide(color: Color(0xFFCDC6B2)),
          right: BorderSide(color: Color(0xFFCDC6B2)),
          bottom: BorderSide(color: Color(0xFFCDC6B2)),
        ),
      ),
      child: Column(
        spacing: 10,
        children: [
          SizedBox(
            height: 40,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Watch((context) => Text(downloadTask.fileName.value)),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: BoxBorder.all(color: Color(0xFFCDC6B2)),
                  ),
                  child: Row(
                    spacing: 10,
                    children: [
                      IconButton(
                        constraints: BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                        iconSize: 14, // 改小这里就行
                        onPressed: () {},
                        icon: Icon(Icons.pause),
                      ),
                      IconButton(
                        constraints: BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                        iconSize: 14, // 改小这里就行
                        onPressed: () {},
                        icon: Icon(Icons.folder),
                      ),
                      IconButton(
                        constraints: BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                        iconSize: 14, // 改小这里就行
                        onPressed: () {},
                        icon: Icon(Icons.delete),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Watch(
            (context) =>
                LinearProgressIndicator(value: downloadTask.progress.value),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Watch(
                (context) => Text(
                  '${formatBytes(downloadTask.downlaodedBytes.value)}/${formatBytes(downloadTask.totalBytes.value ?? 0)}',
                ),
              ),
              Watch(
                (context) => Text(
                  '剩余时间: ${calculateDownloadTime(downloadTask.totalBytes.value ?? 0 - downloadTask.downlaodedBytes.value, downloadTask.speedBytesPerSecond.value)}  ↓${formatBytes(downloadTask.speedBytesPerSecond.value)}/s  §${downloadTask.peerNumbers.value}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  static String calculateDownloadTime(int fileSize, int downloadSpeed) {
    // 防御性判断：速度为0直接返回无限时长
    if (downloadSpeed <= 0) {
      return "下载速度异常";
    }

    // 计算总剩余秒数
    int totalSeconds = fileSize ~/ downloadSpeed;

    // 整除计算时分秒
    int hours = totalSeconds ~/ 3600;
    int remainingSeconds = totalSeconds % 3600;
    int minutes = remainingSeconds ~/ 60;
    int seconds = remainingSeconds % 60;

    // 按规则拼接格式
    if (hours > 0) {
      return '${hours}h${minutes}m${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m${seconds}s';
    } else {
      return '${seconds}s';
    }
  }
}
