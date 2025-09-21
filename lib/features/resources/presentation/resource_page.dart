import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/live_learn_area.dart';
import 'resourcePage/recipePage/food_layer.dart';
import 'resourcePage/socialResourcesPage/social_resources.dart';
import 'resourcePage/decreePage/decree_page.dart';
import 'package:kasih_cross_lingual_app/resourcePage/musicPlayerPage/music_player_redesign.dart';
import 'package:kasih_cross_lingual_app/resourcePage/socialPage/travel.dart';
import 'package:kasih_cross_lingual_app/resourcePage/chatbotPage/chatbot_page.dart';
import 'package:kasih_cross_lingual_app/controls/control_page_and_auth.dart';

class ResourcePage extends StatefulWidget {
  const ResourcePage({super.key, required this.currentPage});
  final IndexControl currentPage;

  @override
  State<ResourcePage> createState() => _ResourcePageState();
}

class _ResourcePageState extends State<ResourcePage> {
  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double listMargin = contextWidth * 0.04;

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
        () {
          Widget widgetHolder = FoodLayerPage(currentPage: widget.currentPage);
          widget.currentPage.pagePush(context.widget, widgetHolder);
        }
      ],
      [
        "RES_MUSIC_PLAYER".tr(),
        Colors.white,
        "assets/backgrounds/musicPlayer.png",
        () {
          Widget itemHolder = MusicPlayerPage(currentPage: widget.currentPage);
          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
      [
        "RES_MAIN_SOCIAL".tr(),
        Colors.white,
        "assets/backgrounds/social_resources.png",
        () {
          Widget itemHolder = SocialResources(currentPage: widget.currentPage);
          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
      [
        "RES_DECREE_TXT".tr(),
        Colors.white,
        "assets/backgrounds/law_icon.png",
        () {
          Widget itemHolder = RelatedDecree(currentPage: widget.currentPage);
          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
      // —— 下面是新增的 Travel 卡 —— 
      [
        "RES_TRAVEL".tr(),
        Colors.white,
        "assets/backgrounds/travel_icon.png",
        () {
          Widget widgetHolder = TravelPage(currentPage: widget.currentPage);
          widget.currentPage.pagePush(context.widget, widgetHolder);
        }
      ],
      // —— 下面是新增的 Chatbot 卡 —— 
      [
        "RES_CHATBOT".tr(),
        Colors.white,
        "assets/backgrounds/chatbot_icon.png",
        () {
          Widget widgetHolder = ChatbotPage(currentPage: widget.currentPage);
          widget.currentPage.pagePush(context.widget, widgetHolder);
        }
      ],
    ];

    return Scaffold(
      appBar: AppBar(toolbarHeight: 0),
      body: Container(
        margin: EdgeInsets.only(left: listMargin, right: listMargin),
        child: ListView.separated(
          itemCount: cardItems.length,
          separatorBuilder: (_, __) => SizedBox(height: contextHeight * 0.01),
          itemBuilder: (_, index) => buildListItem(
            cardItems[index][0],
            cardItems[index][1],
            cardItems[index][2],
            cardItems[index][3],
          ),
        ),
      ),
    );
  }

  Widget buildListItem(
      String title, Color color, String imagePath, Function()? onTap) {
    final double contextHeight = MediaQuery.of(context).size.height;
    double textScale = MediaQuery.of(context).textScaler.scale(1);
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
          ),
          height: 120,
          child: Row(
            children: [
              Expanded(
                child: Center(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24 / textScale,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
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
