import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/resourcePage/live_learn_area.dart';

import '../homePage/foodlayer.dart';
import 'socialResourcesPage/social_resources.dart';
import 'phrasesPage/useful_phrases.dart';
import 'sentencePage/sentece_page.dart';
import 'caringTipsPage/caring_tips.dart';
import 'decreePage/decree_page.dart';
import 'musicPlayerPage/music_player.dart';
import '../controls/control_page_and_auth.dart';

class ResourcePage extends StatefulWidget {
  const ResourcePage({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;

  @override
  State<ResourcePage> createState() => _ResourcePageState();
}

class _ResourcePageState extends State<ResourcePage> {
  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    // final double textScale = MediaQuery.of(context).textScaler.scale(1);
    final double listMargin = contextWidth * 0.04;
    //buildListItem(String title, Color color, String imagePath,
    //Function()? onTap, double textScale)
    // 改成用這邊新增
    List<List<dynamic>> cardItems = [
      [
        "RES_LIVE_LEARN_AREA".tr(),
        Colors.white,
        "assets/backgrounds/learning.png",
            () {
              Widget widgetHolder = LiveLearnArea(currentPage: widget.currentPage);

              widget.currentPage.pagePush(context.widget, widgetHolder);
        }
      ],
      [
        "HOME_DISH_TXT".tr(),
        Colors.white,
        "assets/backgrounds/foodrecipe.png",
            () async {
          // launchUrl(Uri.parse(
          //     "https://youtube.com/playlist?list=PLmBbXd6XQRljH5_XOTc9wH1lRvbC1OAP4&si=y2CKqCmTQ7ghvSdD"));
          Widget widgetHolder = FoodLayerPage(currentPage: widget.currentPage);

          widget.currentPage.pagePush(context.widget, widgetHolder);
        }
      ],
      [
        "RES_MUSIC_PLAYER".tr(),
        Colors.white,
        "assets/backgrounds/musicPlayer.png",
            () {
          Navigator.push(context,MaterialPageRoute(builder: (context) => MusicPlayer()),);
        }
      ],

      // [
      //   "RES_MAIN_CARE".tr(),
      //   Colors.white,
      //   "assets/backgrounds/caring_tips.png",
      //   () {
      //     // 點擊卡片時，導航到目標頁面
      //     Widget itemHolder = CaringTips(
      //       currentPage: widget.currentPage,
      //     );
      //     widget.currentPage.pagePush(context.widget, itemHolder);
      //   }
      // ],
      // [
      //   "RES_MAIN_PHRASES".tr(),
      //   Colors.white,
      //   "assets/backgrounds/useful_phrases.png",
      //   () {
      //     // 點擊卡片時，導航到目標頁面
      //     Widget itemHolder = UsefulPhrases(
      //       currentPage: widget.currentPage,
      //     );
      //     widget.currentPage.pagePush(context.widget, itemHolder);
      //   }
      // ],
      // [
      //   "RES_SENTENCE_TXT".tr(),
      //   Colors.white,
      //   "assets/backgrounds/useful_phrases.png",
      //   () {
      //     // 點擊卡片時，導航到目標頁面
      //     Widget itemHolder = Sentences(
      //       currentPage: widget.currentPage,
      //     );
      //     widget.currentPage.pagePush(context.widget, itemHolder);
      //   }
      // ],
      [
        "RES_MAIN_SOCIAL".tr(),
        Colors.white,
        "assets/backgrounds/social_resources.png",
        () {
          // 點擊卡片時，導航到目標頁面
          Widget itemHolder = SocialResources(
            currentPage: widget.currentPage,
          );
          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
      [
        "RES_DECREE_TXT".tr(),
        Colors.white,
        "assets/backgrounds/law_icon.png",
        () {
          Widget itemHolder = RelatedDecree(
            currentPage: widget.currentPage,
          );
          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ]
    ];
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
      ),
      body: Container(
        margin: EdgeInsets.only(left: listMargin, right: listMargin),
        child: ListView.separated(
          itemCount: cardItems.length, // card number
          separatorBuilder: (context, index) {
            return SizedBox(height: contextHeight * 0.01); // card space
          },
          // build card(名稱，顏色，圖片路徑)
          itemBuilder: (context, index) {
            return buildListItem(cardItems[index][0], cardItems[index][1],
                cardItems[index][2], cardItems[index][3]);
          },
        ),
      ),
    );
  }

  Widget buildListItem(
      String title, Color color, String imagePath, Function()? onTap) {
    final double contextHeight = MediaQuery.of(context).size.height;
    double textScale = MediaQuery.of(context).textScaler.scale(1);
    return InkWell(
      onTap: onTap, // 調用傳入的 onTap 函數
      child: Card(
        elevation: 4, // 陰影
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Container(
          padding: const EdgeInsets.only(left: 10, right: 10),
          decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.all(Radius.circular(10))),

          height: 120, // card height
          child: Row(
            children: [
              // text config
              Expanded(
                child: Center(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24 / textScale, // text size
                      color: Colors.black, //text color
                    ),
                  ),
                ),
              ),
              //image config
              Container(
                width: contextHeight * 0.12,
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
    );
  }
}
