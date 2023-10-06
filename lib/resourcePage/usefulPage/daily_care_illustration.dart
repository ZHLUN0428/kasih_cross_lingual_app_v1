import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../resource_main_page.dart';
import '../../control_page_and_auth.dart';

class DailyCareIllustration extends StatefulWidget {
  const DailyCareIllustration({Key? key, required this.currentPage})
      : super(key: key);
  final IndexControl currentPage;
  @override
  State<DailyCareIllustration> createState() => _DailyCareIllustrationState();
}

class _DailyCareIllustrationState extends State<DailyCareIllustration> {
  final double listMargin = 20.0.w;

  // Sample phonebook data
  final List<Map<String, String>> cardData = [
    {
      'name': 'General Care Skills',
      'phone': '123-456-7890',
    },
    {
      'name': 'Caring for Dementia Patients',
      'phone': '987-654-3210',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        margin: EdgeInsets.only(
            left: listMargin, right: listMargin, top: listMargin),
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
                        print('click');
                      },
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20), // 上下间距
              child: Text(
                'Examples',
                textAlign: TextAlign.left,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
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
                        print('click');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
