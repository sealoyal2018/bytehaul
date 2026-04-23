import 'package:bytehaul/models/download_task.dart';
import 'package:bytehaul/views/home/home_logic.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:signals_flutter/signals_flutter.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key, required this.title});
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
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Column(
          spacing: 10,
          children: [
            SizedBox(
              child: Row(
                spacing: 10,
                children: [
                  FilledButton.icon(
                    icon: Icon(Icons.add),
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                      // fixedSize: Size(130, 22),
                    ),
                    onPressed: logic.incrementCounter,
                    label: Text('添加种子'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                      side: BorderSide(color: Color(0xFFE1E4E9)),
                      iconColor: Color(0xFF3A424A),
                    ),
                    icon: Icon(Icons.add),
                    onPressed: () {},
                    label: Text(
                      "添加链接",
                      style: TextStyle(color: Color(0xFF3A424A)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Watch((context) {
                return DataTable2(
                  columnSpacing: 12,
                  horizontalMargin: 12,
                  minWidth: 910,
                  smRatio: 0.75,
                  lmRatio: 1.5,
                  showCheckboxColumn: false,
                  decoration: BoxDecoration(
                    border: BoxBorder.fromLTRB(
                      top: BorderSide(color: Color(0xFFE1F5F8)),
                    ),
                  ),
                  columns: [
                    DataColumn2(
                      label: Text('名称'),
                      size: ColumnSize.L,
                      fixedWidth: 260,
                    ),
                    DataColumn2(label: Text('大小')),
                    DataColumn2(label: Text('进度')),
                    DataColumn2(label: Text('状态')),
                    DataColumn2(label: Text('下载速度')),
                    DataColumn2(label: Text('上传速度')),
                    DataColumn2(label: Text('剩余时间')),
                  ],
                  rows: List<DataRow>.generate(
                    logic.torrentStore.downloadTasks.length,
                    (index) => _buildRow(context, index),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  DataRow _buildRow(BuildContext context, int i) {
    final downloadTask = logic.torrentStore.downloadTasks[i];
    return DataRow(
      selected: i == logic.selectedRowIndex.value,
      onSelectChanged: (value) {
        if (value == true) {
          logic.selectedRowIndex.value = i;
        } else if (i == logic.selectedRowIndex.value) {
          logic.selectedRowIndex.value = null;
        }
      },
      cells: [
        DataCell(
          Watch(
            (context) => Tooltip(
              message: downloadTask.fileName.value,
              child: Text(
                downloadTask.fileName.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        DataCell(
          Watch((context) => Text(formatBytes(downloadTask.totalBytes.value))),
        ),
        DataCell(
          Container(
            padding: EdgeInsets.only(right: 20),
            child: downloadTask.status.value == DownloadStatus.failed
                ? Tooltip(
                    message: downloadTask.error.value,
                    child: Text(
                      downloadTask.error.value ?? '未知错误',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                : Column(
                    spacing: 3,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        textAlign: TextAlign.start,
                        '${(downloadTask.progress.value * 100).toStringAsFixed(2)}%',
                      ),
                      LinearProgressIndicator(
                        borderRadius: BorderRadius.circular(3.0),
                        minHeight: 6,
                        color: calcColor(downloadTask.status.value),
                        value: downloadTask.progress.value,
                      ),
                    ],
                  ),
          ),
        ),
        DataCell(
          Watch(
            (context) => Text(
              _calcStatusString(downloadTask.status.value),
              style: TextStyle(color: calcColor(downloadTask.status.value)),
            ),
          ),
        ),
        DataCell(
          Watch(
            (context) =>
                Text('${formatBytes(downloadTask.downloadRate.value)}/s'),
          ),
        ),
        DataCell(
          Watch(
            (context) =>
                Text('${formatBytes(downloadTask.uploadRate.value)}/s'),
          ),
        ),
        DataCell(
          Text(
            calculateDownloadTime(
              downloadTask.totalBytes.value -
                  downloadTask.downlaodedBytes.value,
              downloadTask.downloadRate.value,
            ),
          ),
        ),
      ],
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
    return '$hours:$minutes:$seconds';
  }

  static Color calcColor(DownloadStatus status) {
    if (status == DownloadStatus.completed) {
      return Color(0xFF39B158);
    }
    if (status == DownloadStatus.downloading) {
      return Color(0xFF307AF8);
    }
    if (status == DownloadStatus.failed) {
      return Color(0xFFF14C4C);
    }

    return Color(0xFF5C6471); // #54585B
  }

  static String _calcStatusString(DownloadStatus status) {
    if (status == DownloadStatus.completed) {
      return "已完成";
    }
    if (status == DownloadStatus.downloading) {
      return "下载中";
    }
    if (status == DownloadStatus.failed) {
      return "失败";
    }
    if (status == DownloadStatus.paused) {
      return "暂停";
    }
    if (status == DownloadStatus.paused) {
      return "已取消";
    }

    return "待处理"; // #54585B
  }
}
