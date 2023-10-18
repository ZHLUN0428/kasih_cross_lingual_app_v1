// ignore_for_file: unused_local_variable, unused_import

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../controls/control_page_and_auth.dart';

class PersonalList extends StatefulWidget {
  const PersonalList({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;
  @override
  State<PersonalList> createState() => _PersonalListState();
}

class _PersonalListState extends State<PersonalList> {
  final double listMargin = 20.0.w;

  // TODO: List，這邊可以設計一功能讓使用者可以自己新增功能，egs.
  // 匯款帳號、電話號碼、某某某功能等
  final List<Map<String, String>> cardData = [
    {
      'name': '匯錢',
      'translate': '123-456-7890',
    },
    {
      'name': 'Caring for Dementia Patients',
      'translate': '987-654-3210',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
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
                  cardInfo['translate'] ?? '',
                  textScale),
            );
          },
        ),
      ),
    );
  }

  Widget buildListItem(String title, Color color, IconData icon,
      String translate, double textScale) {
    return InkWell(
      onTap: () {
        debugPrint("$title tapped!");
      },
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
                        fontSize: 15 / textScale,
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
