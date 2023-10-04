import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'caring_tips.dart';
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
            itemCount: 3, // 卡片數目
            separatorBuilder: (context, index) {
              return const SizedBox(height: 16.0); // 卡片間距
            },
            // 創建卡片(名稱，顏色，圖片路徑)
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  // 第一個card和appbar之間的間距
<<<<<<< HEAD
                  child: buildListItem("Caring Tips", Colors.white,
                      "assets/resource/Flat_tick_icon.svg.png", () {
                    // 點擊卡片時，導航到目標頁面
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CaringTips()),
                    );
                  }),
=======
                  child: buildListItem("Item 1", Colors.white,
                      "assets/resource/Flat_tick_icon.svg.png"),
>>>>>>> 0243a40aa9e812e5187cafebb82178c4fc250c19
                );
              } else if (index == 1) {
                return buildListItem(
                    "Useful Phrases", Colors.white, "assets/image2.png", () {
                  // 點擊卡片時，導航到目標頁面
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CaringTips()),
                  );
                });
              } else if (index == 2) {
                return buildListItem(
                    "Social Resources", Colors.white, "assets/image3.png", () {
                  // 點擊卡片時，導航到目標頁面
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CaringTips()),
                  );
                });
              }
              return const SizedBox(); // 防止錯誤
            },
          ),
        ),
      ),
    );
  }

  Widget buildListItem(
      String title, Color color, String imagePath, Function()? onTap) {
    return InkWell(
      onTap: onTap, // 調用傳入的 onTap 函數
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
