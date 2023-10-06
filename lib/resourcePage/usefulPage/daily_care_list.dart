import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kasih_cross_lingual_app/resourcePage/usefulPage/daily_care_illustration.dart';
import '../resource_main_page.dart';
import '../../control_page_and_auth.dart';

class DailyCareList extends StatefulWidget {
  const DailyCareList({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;
  @override
  State<DailyCareList> createState() => _DailyCareListState();
}

class _DailyCareListState extends State<DailyCareList> {
  final double listMargin = 20.0.w;

  // TODO: phrases list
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
      ),
      body: Container(
        margin: EdgeInsets.only(left: listMargin, right: listMargin),
        child: ListView.separated(
          itemCount: cardData.length,
          separatorBuilder: (context, index) {
            return const SizedBox(height: 2.0); // Card spacing
          },
          // Create cards (name, color)
          itemBuilder: (context, index) {
            final cardInfo = cardData[index];
            return Padding(
              padding: const EdgeInsets.only(top: 16.0),
              // Spacing between the first card and app bar
              child: buildListItem(
                  cardInfo['name'] ?? '', // Get name
                  Colors.white,
                  Icons.arrow_right,
                  cardInfo['translate'] ?? '', () {
                // 點擊卡片時，導航到目標頁面
                Widget itemHolder = DailyCareIllustration(
                  currentPage: widget.currentPage,
                );
                widget.currentPage.pagePush(context.widget, itemHolder);
              }),
            );
          },
        ),
      ),
    );
  }

  Widget buildListItem(String title, Color color, IconData icon,
      String translate, Function()? onTap) {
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
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8.0), // Vertical spacing
                    Text(
                      translate,
                      style: const TextStyle(
                        fontSize: 15,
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

//TODO: 返回畫面會有錯誤