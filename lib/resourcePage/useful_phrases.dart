import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kasih_cross_lingual_app/resourcePage/daily_care_list.dart';
import 'package:kasih_cross_lingual_app/resourcePage/personal_list.dart';
import 'resource_main_page.dart';
import '../control_page_and_auth.dart';

class UsefulPhrases extends StatefulWidget {
  const UsefulPhrases({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;
  @override
  State<UsefulPhrases> createState() => _UsefulPhrasesState();
}

class _UsefulPhrasesState extends State<UsefulPhrases> {
  final double listMargin = 20.0.w;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
      ),
      body: Container(
        margin: EdgeInsets.only(left: listMargin, right: listMargin),
        child: ListView.separated(
          itemCount: 2, //card numbers
          separatorBuilder: (context, index) {
            return const SizedBox(height: 16.0); // cards' space
          },
          //build card(名稱，顏色，圖片路徑)
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(top: 16.0),
                // 第一個card和appbar之間的間距
                child: buildListItem("Daily Care", Colors.white,
                    "assets/backgrounds/daily_care.png", () {
                  // 點擊卡片時，導航到目標頁面
                  Widget itemHolder = DailyCareList(
                    currentPage: widget.currentPage,
                  );
                  widget.currentPage.pagePush(context.widget, itemHolder);
                }),
              );
            } else if (index == 1) {
              return buildListItem(
                  "Personal", Colors.white, "assets/backgrounds/personal.png", () {
                  // 點擊卡片時，導航到目標頁面
                  Widget itemHolder = PersonalList(
                    currentPage: widget.currentPage,
                  );
                  widget.currentPage.pagePush(context.widget, itemHolder);
                });
            }
            return const SizedBox(); // 防止錯誤
          },
        ),
      ),
    );
  }

  Widget buildListItem(String title, Color color, String imagePath, Function()? onTap) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 0, // 陰影效果
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Stack(
          children: [
            ColorFiltered(
              colorFilter: const ColorFilter.mode(
                Color.fromRGBO(206, 59, 59, 0.3), // RGB color with 30% opacity
                BlendMode.srcOver, // This blend mode overlays the color
              ),
              child: Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(imagePath), //img
                    fit: BoxFit.cover,
                  ),
                ),
                height: 120, // card height
              ),
            ),
            Positioned.fill( //position a child widget in a stack
              child: Center(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
