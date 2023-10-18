// ignore_for_file: unused_local_variable, unused_import

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../controls/control_page_and_auth.dart';

class DailyCareIllustration extends StatefulWidget {
  const DailyCareIllustration({Key? key, required this.currentPage})
      : super(key: key);
  final IndexControl currentPage;
  @override
  State<DailyCareIllustration> createState() => _DailyCareIllustrationState();
}

class _DailyCareIllustrationState extends State<DailyCareIllustration> {
  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    final double listMargin = contextWidth * 0.05;
    // Sample phonebook data

    return Container(
      margin:
          EdgeInsets.only(left: listMargin, right: listMargin, top: listMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 100,
            child: Card(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text('test1'), //TODO: 將創建CONTAINER另寫function才能創不同卡片
                      Text("test1"),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.volume_up,
                      color: Colors.red,
                    ),
                    onPressed: () {
                      debugPrint('click');
                    },
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20), // 上下间距
            child: Text(
              'Examples',
              textAlign: TextAlign.left,
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 20 / textScale),
            ),
          ),
          SizedBox(
            height: 100,
            child: Card(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text('上行文本'),
                      Text('下行文本'),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.volume_up,
                      color: Colors.red,
                    ),
                    onPressed: () {
                      debugPrint('click');
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
