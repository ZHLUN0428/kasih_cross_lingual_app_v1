import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../control_page_and_auth.dart';

class ResourcePage extends StatefulWidget {
  const ResourcePage({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;

  @override
  State<ResourcePage> createState() => _ResourcePageState();
}

class _ResourcePageState extends State<ResourcePage> {
  final double listMargin = 20.0.w;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
      ),
      body: Container(
        margin: EdgeInsets.only(left: listMargin, right: listMargin),
        child: Expanded(
          child: ListView.separated(
            itemCount: 3, //卡片數目
            separatorBuilder: (context, index) {
              return const SizedBox(height: 16.0); // 卡片間距
            },
            //build card(名稱，顏色，圖片路徑)
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  // 第一個card和appbar之間的間距
                  child: buildListItem("Item 1", Colors.white,
                      "assets/resource/Flat_tick_icon.svg.png"),
                );
              } else if (index == 1) {
                return buildListItem(
                    "Item 2", Colors.white, "assets/image2.png");
              } else if (index == 2) {
                return buildListItem(
                    "Item 3", Colors.white, "assets/image3.png");
              }
              return const SizedBox(); // 防止錯誤
            },
          ),
        ),
      ),
    );
  }

  Widget buildListItem(String title, Color color, String imagePath) {
    return InkWell(
      onTap: () {
        // card click
        print("$title tapped!");
      },
      child: Card(
        elevation: 4, // 陰影效果
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Container(
            color: color,
            height: 120, // card height
            child: Row(
              children: [
                // text config
                Expanded(
                  child: Center(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 24, // text size
                        color: Colors.black, // text color
                      ),
                    ),
                  ),
                ),
                //img config
                Container(
                  width: 100, // 圖片寬度
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(imagePath),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
