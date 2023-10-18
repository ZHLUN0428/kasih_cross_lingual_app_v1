// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kasih_cross_lingual_app/resourcePage/usefulPage/daily_care_illustration.dart';

import '../../controls/control_page_and_auth.dart';

class DailyCareList extends StatefulWidget {
  const DailyCareList({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;
  @override
  State<DailyCareList> createState() => _DailyCareListState();
}

class _DailyCareListState extends State<DailyCareList> {
  final double listMargin = 20.0.w;

  // TODO: phrases list

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    //list
    final List<Map<String, String>> cardData = [
      {
        'name': '豬肉',
        'translate': 'pork',
      },
      {
        'name': '阿公',
        'translate': 'papa',
      },
    ];

    List<Widget> cardWidgets = [];
    for (final cardInfo in cardData) {
      cardWidgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 16.0),
          // Spacing between the first card and app bar
          child: buildListItem(
            cardInfo['name'] ?? '', // Get name
            Colors.white,
            Icons.arrow_right,
            cardInfo['translate'] ?? '',
            textScale,
            () {
              // 點擊卡片時，導航到目標頁面
              Widget itemHolder = DailyCareIllustration(
                currentPage: widget.currentPage,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            },
          ),
        ),
      );
    }

    return Container(
      margin: EdgeInsets.only(left: listMargin, right: listMargin),
      child: Column(
        children: cardWidgets,
      ),
    );
  }

  Widget buildListItem(String title, Color color, IconData icon,
      String translate, double textScale, Function()? onTap) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 4, // Adds elevation (shadow) to the card
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Container(
          color: color,
          height: 80, // Card height
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2, // Show at most 1 line of text
                      overflow: TextOverflow
                          .ellipsis, // Show ellipsis (...) if text overflows
                      style: TextStyle(
                        fontSize: 18 / textScale,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8.0), // Vertical spacing
                    Text(
                      translate,
                      style: TextStyle(
                        fontSize: 13 / textScale,
                        color: Colors.black, // or any other color
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(), // Use Spacer to align elements to the right
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Icon(
                  icon,
                  color: Colors.black,
                  size: 32.0, // Icon size
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
