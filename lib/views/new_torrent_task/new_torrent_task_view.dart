import 'new_torrent_task_logic.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

class NewTorrentTaskView extends StatelessWidget {
  final logic = GetIt.I<NewTorrentTaskLogic>();
  NewTorrentTaskView({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: EdgeInsets.all(0),
      titlePadding: EdgeInsets.only(top: 15, left: 10, right: 10),
      actionsPadding: EdgeInsets.only(bottom: 15, left: 10, right: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      title: Text('添加链接'),
      content: Container(
        height: 40,
        width: 350,
        child: Row(
          spacing: 10,
          children: [
            Text('链接:'),
            Expanded(
              child: TextField(
                onChanged: logic.setTorrentPath,
                decoration: InputDecoration(
                  suffix: TextButton(onPressed: () {}, child: Text('选择')),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.0),
            ),
          ),
          onPressed: logic.cancelHandle,
          child: Text('取消'),
        ),
        FilledButton(onPressed: logic.confirmHandle, child: Text('确认')),
      ],
    );
  }
}
