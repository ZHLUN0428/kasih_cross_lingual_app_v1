import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart'; // 左右滑圖片
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controls/control_page_and_auth.dart';
import '../functions/PDF_viewer_page.dart';
import '../resourcePage/liveLearningPage/caringTipsPage/caring_tips.dart';
import '../resourcePage/liveLearningPage/caringTipsPage/book_selection.dart';
import '../resourcePage/resource_main_page.dart';
import '../resourcePage/SocialResourcesPage/social_resources.dart';
import '../resourcePage/recipePage/food_layer.dart';
import '1955_line_contact_page.dart';
import '../resourcePage/musicPlayerPage/music_player_redesign.dart';

class HomePage extends StatefulWidget {
  final IndexControl currentPage;
  const HomePage({super.key, required this.currentPage});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int carouselIndex = 0;
  List<List<dynamic>> homepageCarouselItems = [];

  @override
  void initState() {
    super.initState();
    _loadStaticCarouselItems();
    // 在 didChangeDependencies 中加載動態項目
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadDynamicCarouselItems();
  }

  void _loadStaticCarouselItems() {
    homepageCarouselItems.addAll([
      [
        'HOME_CAROUS_1955_TXT'.tr(),
        'assets/1955/image.png',
        () async {
          Widget widgetHolder =
              LineContactPage(currentPage: widget.currentPage);
          widget.currentPage.pagePush(context.widget, widgetHolder);
        },
        1 // 靜態項目的順序
      ],
      [
        'HOME_EMERG_TELEPHONE_TXT'.tr(),
        'assets/backgrounds/Home_emerg_phoneList.png',
        () {
          Widget widgetHolder = ResourcePage(currentPage: widget.currentPage);
          widget.currentPage.runToCertainPage(widgetHolder,
              SocialResources(currentPage: widget.currentPage), 2);
        },
        3
      ],
      [
        'HOME_DISH_TXT'.tr(),
        'assets/backgrounds/Home_dish.png',
        () async {
          Widget widgetHolder = FoodLayerPage(currentPage: widget.currentPage);
          widget.currentPage.pagePush(context.widget, widgetHolder);
        },
        2
      ]
    ]);
  }

  Future<void> _loadDynamicCarouselItems() async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference carouselRef = firestore.collection('carouselItems');

    String currentLanguageCode = context.locale.languageCode; // 獲取當前語言代碼

    QuerySnapshot querySnapshot = await carouselRef.get();
    List<QueryDocumentSnapshot> docs = querySnapshot.docs;

    List<List<dynamic>> dynamicItems = docs.map((doc) {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      String localizedText =
          data['text'][currentLanguageCode] ?? data['text']['id'];
      String url =
          data['url'][currentLanguageCode] ?? data['url']['id']; // 根據語言選擇 URL

      return [
        localizedText,
        data['imagePath'],
        () async {
          await launchUrl(Uri.parse(url));
        },
        data['order'] ?? 0 // 如果沒有 order 字段，默認為 0
      ];
    }).toList();

    // 合併靜態和動態項目
    List<List<dynamic>> allItems = [
      ...homepageCarouselItems, // 靜態項目
      ...dynamicItems // 動態項目
    ];

    // 根據 order 字段進行排序
    allItems.sort((a, b) => (a[3] as int).compareTo(b[3] as int));

    setState(() {
      if (mounted) {
        homepageCarouselItems =
            allItems.map((item) => item.sublist(0, 3)).toList();
      } // 移除 order 字段
    });
  }

  @override
  Widget build(BuildContext context) {
    // context width and height
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    final double carouselMargin = contextWidth * 0.05;
    final double carouselHeight = contextHeight * 0.3;

    // cards 下面
    final double bottomItemMargin = contextWidth * 0.04;
    const double bottomBorderRadius = 10.0;
    final double bottomTwoCardWidth = contextWidth * 0.43;
    final double bottomTwoCardHeight = contextHeight * 0.15;
    const double carouselWidth = double.infinity;
    const int carouselItemCnt = 3;

    // carousel
    List<Widget> carouselItems = _buildCarousel(
        homepageCarouselItems,
        carouselWidth,
        carouselHeight,
        bottomItemMargin,
        carouselMargin,
        textScale);
    List<Widget> carouselPages =
        _buildCarouselPage(homepageCarouselItems, carouselItemCnt);

    return Container(
      margin: EdgeInsets.only(left: carouselMargin, right: carouselMargin),
      child: Column(
        children: [
          CarouselSlider(
            options: CarouselOptions(
              height: carouselHeight,
              viewportFraction: 1,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 4),
              enlargeCenterPage: true,
              onPageChanged: (index, reason) {
                setState(() {
                  carouselIndex = index;
                });
              },
            ),
            items: carouselItems.map((Widget container) {
              return Builder(
                builder: (BuildContext context) {
                  return container;
                },
              );
            }).toList(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: carouselPages,
          ),
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "HOME_FEAT_TXT".tr(),
                style:
                    TextStyle(fontFamily: "roboto", fontSize: 24 / textScale),
              ),
            ),
          ),
          Expanded(
              child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                      ),
                      width: bottomTwoCardWidth,
                      height: bottomTwoCardHeight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(bottomBorderRadius),
                            ),
                            splashFactory: InkSparkle.splashFactory,
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.red[100]),
                        onPressed: () {
                          Widget widgetHolder =
                              CaringTips(currentPage: widget.currentPage);
                          widget.currentPage.runToCertainPage(
                              widgetHolder,
                              const PDFViewerPage(
                                  pdfAssetPath:
                                      'assets/resource/daily_care.pdf'),
                              2);
                        },
                        child: Stack(
                          children: [
                            Positioned(
                                bottom: bottomTwoCardHeight * 0.05,
                                right: 0,
                                child: SizedBox(
                                  height: bottomTwoCardHeight * 0.6,
                                  width: bottomTwoCardWidth * 0.5,
                                  child: const Opacity(
                                    opacity: 0.5,
                                    child: Image(
                                      image: AssetImage(
                                          "assets/backgrounds/Home_dailyCare.png"),
                                    ),
                                  ),
                                )),
                            Positioned(
                                top: bottomTwoCardHeight * 0.1,
                                left: 0,
                                child: SizedBox(
                                  height: bottomTwoCardHeight * 0.6,
                                  width: bottomTwoCardWidth * 0.8,
                                  child: Text(
                                    "HOME_DAILY_CARE_TXT".tr(),
                                    style: TextStyle(
                                      color: const Color(0xFF3E454F),
                                      fontSize: 22 / textScale,
                                      fontFamily: 'Roboto',
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                )),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: bottomItemMargin,
                  ),
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                      ),
                      width: bottomTwoCardWidth,
                      height: bottomTwoCardHeight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(bottomBorderRadius),
                            ),
                            splashFactory: InkSparkle.splashFactory,
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.red[100]),
                        onPressed: () {
                          Widget widgetHolder =
                              MusicPlayerPage(currentPage: widget.currentPage);
                          widget.currentPage
                              .pagePush(context.widget, widgetHolder);
                        },
                        child: Stack(
                          children: [
                            Positioned(
                                bottom: bottomTwoCardHeight * 0.05,
                                right: 0,
                                child: SizedBox(
                                  height: bottomTwoCardHeight * 0.6,
                                  width: bottomTwoCardWidth * 0.5,
                                  child: const Opacity(
                                    opacity: 0.5,
                                    child: Image(
                                      colorBlendMode: BlendMode.darken,
                                      image: AssetImage(
                                          "assets/backgrounds/musicPlayer.png"),
                                    ),
                                  ),
                                )),
                            Positioned(
                                top: bottomTwoCardHeight * 0.1,
                                left: 0,
                                child: SizedBox(
                                  height: bottomTwoCardHeight * 0.6,
                                  width: bottomTwoCardWidth * 0.8,
                                  child: Text(
                                    "RES_MUSIC_PLAYER".tr(),
                                    style: TextStyle(
                                      color: const Color(0xFF3E454F),
                                      fontSize: 22 / textScale,
                                      fontFamily: 'Roboto',
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                )),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: contextHeight * 0.02,
              ),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                      ),
                      width: bottomTwoCardWidth,
                      height: bottomTwoCardHeight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(bottomBorderRadius),
                            ),
                            splashFactory: InkSparkle.splashFactory,
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.red[100]),
                        onPressed: () {
                          Widget widgetHolder =
                              CaringTips(currentPage: widget.currentPage);
                          widget.currentPage.runToCertainPage(
                              widgetHolder,
                              const PDFViewerPage(
                                  pdfAssetPath:
                                      'assets/resource/wound_care.pdf'),
                              2);
                        },
                        child: Stack(
                          children: [
                            Positioned(
                                bottom: bottomTwoCardHeight * 0.05,
                                right: 0,
                                child: SizedBox(
                                  height: bottomTwoCardHeight * 0.6,
                                  width: bottomTwoCardWidth * 0.5,
                                  child: const Opacity(
                                    opacity: 0.5,
                                    child: Image(
                                      image: AssetImage(
                                          "assets/backgrounds/Home_woundCare.png"),
                                    ),
                                  ),
                                )),
                            Positioned(
                                top: bottomTwoCardHeight * 0.1,
                                left: 0,
                                child: SizedBox(
                                  height: bottomTwoCardHeight * 0.6,
                                  width: bottomTwoCardWidth * 0.8,
                                  child: Text(
                                    "HOME_WOUND_CARE_TXT".tr(),
                                    style: TextStyle(
                                      color: const Color(0xFF3E454F),
                                      fontSize: 22 / textScale,
                                      fontFamily: 'Roboto',
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                )),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: bottomItemMargin,
                  ),
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                      ),
                      width: bottomTwoCardWidth,
                      height: bottomTwoCardHeight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(bottomBorderRadius),
                            ),
                            splashFactory: InkSparkle.splashFactory,
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.red[100]),
                        onPressed: () {
                          Widget widgetHolder =
                              CaringTips(currentPage: widget.currentPage);
                          widget.currentPage.runToCertainPage(widgetHolder,
                              BookSelect(currentPage: widget.currentPage), 2);
                        },
                        child: Stack(
                          children: [
                            Positioned(
                                bottom: bottomTwoCardHeight * 0.05,
                                right: 0,
                                child: SizedBox(
                                  height: bottomTwoCardHeight * 0.6,
                                  width: bottomTwoCardWidth * 0.5,
                                  child: const Opacity(
                                    opacity: 0.5,
                                    child: Image(
                                      colorBlendMode: BlendMode.darken,
                                      image: AssetImage(
                                          "assets/backgrounds/Home_dementiaCare.png"),
                                    ),
                                  ),
                                )),
                            Positioned(
                                top: bottomTwoCardHeight * 0.1,
                                left: 0,
                                child: SizedBox(
                                  height: bottomTwoCardHeight * 0.6,
                                  width: bottomTwoCardWidth * 0.8,
                                  child: Text(
                                    "HOME_DEMENTIA_CARE_TXT".tr(),
                                    style: TextStyle(
                                      color: const Color(0xFF3E454F),
                                      fontSize: 22 / textScale,
                                      fontFamily: 'Roboto',
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                )),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ))
        ],
      ),
    );
  }

  List<Widget> _buildCarousel(
    dynamic homepageCarouselItems,
    double carouselWidth,
    double carouselHeight,
    double bottomItemMargin,
    double carouselMargin,
    double textScale,
  ) {
    return [
      for (var item in homepageCarouselItems)
        Container(
          margin: EdgeInsets.only(top: carouselMargin, bottom: carouselMargin),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(bottomItemMargin)),
              image: DecorationImage(
                  colorFilter: ColorFilter.mode(
                      Colors.red.withOpacity(0.4), BlendMode.darken),
                  fit: BoxFit.cover,
                  image: AssetImage(item[1]))),
          width: carouselWidth,
          height: carouselHeight,
          child: TextButton(
              onPressed: item[2],
              child: Container(
                alignment: Alignment.center,
                child: Text(
                  item[0],
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 30 / textScale,
                      fontWeight: FontWeight.w700),
                ),
              )),
        ),
      // 添加更多的 Carousel Item
    ];
  }

  List<Widget> _buildCarouselPage(
      dynamic homepageCarouselItems, int carouselItemCnt) {
    return [
      for (int i = 0; i < homepageCarouselItems.length; i++)
        Container(
          height: 10,
          width: 10,
          margin: const EdgeInsets.only(left: 10, right: 10),
          decoration: BoxDecoration(
            color: carouselIndex == i ? Colors.red : Colors.grey,
            shape: BoxShape.circle,
          ),
        )
    ];
  }
}

// 這個 widget 讓別人知道還在製作
class UnderConstructionWidget extends StatelessWidget {
  const UnderConstructionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        "Under Construction",
        style: TextStyle(
          fontSize: 24.0,
          fontWeight: FontWeight.bold,
          color: Colors.red,
        ),
      ),
    );
  }
}
