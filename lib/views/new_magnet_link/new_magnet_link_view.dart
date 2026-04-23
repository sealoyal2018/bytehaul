import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'new_magnet_link_logic.dart';

class NewMagnetLinkView extends StatelessWidget {
  final logic = GetIt.I<NewMagnetLinkLogic>();
  NewMagnetLinkView({super.key});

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
                onChanged: logic.setLink,
                decoration: InputDecoration(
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
        FilledButton(
          onPressed: logic.confirmHandle,
          child: Text('确认'),
        ),
      ],
    );
  }
}
