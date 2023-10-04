import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'resource_main_page.dart';
import '../control_page_and_auth.dart';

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
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
      ),
      body: Container(
        margin: EdgeInsets.only(left: listMargin, right: listMargin),
        child: Expanded(
          child: ListView.separated(
            itemCount: 2, //卡片數目
            separatorBuilder: (context, index) {
              return const SizedBox(height: 16.0); // 卡片間距
            },
            //創建卡片(名稱，顏色，圖片路徑)
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  // 第一個card和appbar之間的間距
                  child: buildListItem("Item 1", Colors.white,
                      "assets/resource/Flat_tick_icon.svg.png"),
                );
              } else if (index == 1) {
                return buildListItem("Item 2", Colors.white,
                    "assets/resource/Flat_tick_icon.svg.png");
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
        // 处理点击事件
        print("$title tapped!");
      },
      child: Card(
        elevation: 4, // 阴影效果
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Container(
            color: color,
            height: 120, // 卡片的高度
            child: Row(
              children: [
                // 文本設定
                Expanded(
                  child: Center(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 24, // 文本大小
                        color: Colors.black, // 文本颜色
                      ),
                    ),
                  ),
                ),
                //圖片設定
                Container(
                  width: 100, // 图片宽度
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
