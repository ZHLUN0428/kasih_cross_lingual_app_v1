// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controls/control_page_and_auth.dart';

class CaringTips extends StatefulWidget {
  const CaringTips({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;
  @override
  State<CaringTips> createState() => _CaringTipsState();
}

class _CaringTipsState extends State<CaringTips> {
  final double listMargin = 20.0.w;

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
                child: buildListItem("General Caring Skills", Colors.white,
                    "assets/backgrounds/general_caring.png", textScale),
              );
            } else if (index == 1) {
              return buildListItem(
                  "    Taking Care of \nDementia Patients",
                  Colors.white,
                  "assets/backgrounds/taking_care.png",
                  textScale);
            }
            return const SizedBox(); // 防止錯誤
          },
        ),
      ),
    );
  }

  Widget buildListItem(
      String title, Color color, String imagePath, double textScale) {
    return InkWell(
      onTap: () {
        debugPrint("$title tapped!");
      },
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
            Positioned.fill(
              //position a child widget in a stack
              child: Center(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 24 / textScale,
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
