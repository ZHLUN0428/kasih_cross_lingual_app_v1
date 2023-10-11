import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kasih_cross_lingual_app/resourcePage/SocialResourcesPage/social_resources.dart';
import 'package:kasih_cross_lingual_app/resourcePage/usefulPage/useful_phrases.dart';
<<<<<<< HEAD
import 'caringTipsPage/caring_tips.dart';
import '../control_page_and_auth.dart';
=======
import 'caring_tips.dart';
import '../controls/control_page_and_auth.dart';
>>>>>>> 356b6dd8c58fe1f64ddd7393ca36b6c5152b87e7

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
        child: ListView.separated(
          itemCount: 3, // card number
          separatorBuilder: (context, index) {
            return const SizedBox(height: 16.0); // card space
          },
          // build card(名稱，顏色，圖片路徑)
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(top: 16.0),
                // 第一個card和appbar之間的間距
                child: buildListItem("RES_MAIN_CARE".tr(), Colors.white,
                    "assets/backgrounds/caring_tips.png", () {
                  // 點擊卡片時，導航到目標頁面
                  Widget itemHolder = CaringTips(
                    currentPage: widget.currentPage,
                  );
                  widget.currentPage.pagePush(context.widget, itemHolder);
                }),
              );
            } else if (index == 1) {
              return buildListItem("RES_MAIN_PHRASES".tr(), Colors.white,
                  "assets/backgrounds/useful_phrases.png", () {
                // 點擊卡片時，導航到目標頁面
                Widget itemHolder = UsefulPhrases(
                  currentPage: widget.currentPage,
                );
                widget.currentPage.pagePush(context.widget, itemHolder);
              });
            } else if (index == 2) {
              return buildListItem("RES_MAIN_SOCIAL".tr(), Colors.white,
                  "assets/backgrounds/social_resources.png", () {
                // 點擊卡片時，導航到目標頁面
                Widget itemHolder = SocialResources(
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

  Widget buildListItem(
      String title, Color color, String imagePath, Function()? onTap) {
    return InkWell(
      onTap: onTap, // 調用傳入的 onTap 函數
      child: Card(
        elevation: 4, // 陰影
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
                        color: Colors.black, //text color
                      ),
                    ),
                  ),
                ),
                //image config
                Container(
                  width: 100,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(imagePath),
                      fit: BoxFit.contain,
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
