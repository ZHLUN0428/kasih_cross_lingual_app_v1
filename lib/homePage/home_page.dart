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

class HomePage extends StatefulWidget {
  final IndexControl currentPage;
  const HomePage({super.key, required this.currentPage});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int carouselIndex = 0;
  // [ItemTxt, ImagePosition, Url]

  @override
  Widget build(BuildContext context) {
    List<List<dynamic>> homepageCarouselItems = [
      // 以後可以新增 url 在最後一個欄位
      [
        'HOME_CAROUS_1955_TXT'.tr(),
        'assets/1955/image.png',
        () async {
          Widget widgetHolder =
              LineContactPage(currentPage: widget.currentPage);
          widget.currentPage.pagePush(context.widget, widgetHolder);
        }
      ],
      [
        'HOME_NEWS_TXT'.tr(),
        'assets/backgrounds/Home_news.png',
        () async {
          launchUrl(Uri.parse("https://www.bli.gov.tw/"));
        }
      ],
      [
        'ACC_INVESTIGATE'.tr(),
        'assets/backgrounds/Home_Survey.jpg',
        () async {
          launchUrl(Uri.parse("ACC_COLLECTFOURM".tr()));
        }
      ],
      [
        'HOME_EMERG_TELEPHONE_TXT'.tr(),
        'assets/backgrounds/Home_emerg_phoneList.png',
        () {
          Widget widgetHolder = ResourcePage(currentPage: widget.currentPage);
          widget.currentPage.runToCertainPage(widgetHolder,
              SocialResources(currentPage: widget.currentPage), 2);
        }
      ],
      [
        'HOME_DISH_TXT'.tr(),
        'assets/backgrounds/Home_dish.png',
        () async {
          Widget widgetHolder = FoodLayerPage(currentPage: widget.currentPage);
          widget.currentPage.pagePush(context.widget, widgetHolder);
        }
      ]
    ];
    // context width and height
    // carousel 上面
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
    const int carouselItemCnt = 3; // 到時候有多少東西用這個建立，也可以建立資料庫讓他讀資料庫和連結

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
            //NOTE: 上方的 slider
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
            // NOTE: slider 的 page 編號
            mainAxisAlignment: MainAxisAlignment.center,
            children: carouselPages,
          ),
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              // 字體都在這邊設置，之後會全部統一
              child: Text(
                "HOME_FEAT_TXT".tr(),
                style:
                    TextStyle(fontFamily: "roboto", fontSize: 24 / textScale),
              ),
            ),
          ),
          // 下方 Feature
          Expanded(
              child: Column(
            children: [
              // 原本的設計是上面有一條大的按鈕，現在老師要求把壓力量表放到首頁
              // 看看之後有沒有要改，兩個版本之後刪除
              // Row(
              //   children: [
              //     Expanded(
              //       child: Container(
              //         width: contextWidth - 2 * carouselMargin, // 讓他延展
              //         height: bottomTwoCardHeight,
              //         margin: EdgeInsets.only(bottom: bottomItemMargin),
              //         decoration: const BoxDecoration(
              //           shape: BoxShape.rectangle,
              //           color: Colors.white,
              //         ),
              //         child: ElevatedButton(
              //           style: ElevatedButton.styleFrom(
              //               shape: RoundedRectangleBorder(
              //                 borderRadius:
              //                     BorderRadius.circular(bottomBorderRadius),
              //               ),
              //               splashFactory: InkSparkle.splashFactory,
              //               backgroundColor: Colors.white,
              //               foregroundColor: Colors.red[100]),
              //           onPressed: () {
              //             Widget widgetHolder =
              //                 CaringTips(currentPage: widget.currentPage);
              //             widget.currentPage.runToCertainPage(
              //                 widgetHolder,
              //                 const PDFViewerPage(
              //                     pdfAssetPath:
              //                         'assets/resource/daily_care.pdf'),
              //                 2);
              //           },
              //           child: Stack(
              //             children: [
              //               Positioned(
              //                   top: bottomTwoCardHeight * 0.5,
              //                   left: 0,
              //                   child: Text(
              //                     "HOME_DAILY_CARE_TXT".tr(),
              //                     style: TextStyle(
              //                       color: const Color(0xFF3E454F),
              //                       fontSize: 22 / textScale,
              //                       fontFamily: 'Roboto',
              //                       fontWeight: FontWeight.w500,
              //                       height: 0.05,
              //                     ),
              //                   )),
              //               Positioned(
              //                 right: 0,
              //                 child: Container(
              //                   margin:
              //                       EdgeInsets.only(right: contextWidth * 0.1),
              //                   child: const Opacity(
              //                     opacity: 0.5,
              //                     child: Image(
              //                       fit: BoxFit.fill,
              //                       image: AssetImage(
              //                           "assets/backgrounds/Home_dailyCare.png"),
              //                     ),
              //                   ),
              //                 ),
              //               ),
              //             ],
              //           ),
              //         ),
              //       ),
              //     )
              //   ],
              // ),
              Row(
                children: [
                  // topLeft
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                      ),
                      width: bottomTwoCardWidth,
                      height: bottomTwoCardHeight,
                      child: ElevatedButton(
                        // 按鈕外觀設定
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
                  // top right
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                      ),
                      width: bottomTwoCardWidth,
                      height: bottomTwoCardHeight,
                      child: ElevatedButton(
                        // 按鈕外觀設定
                        style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(bottomBorderRadius),
                            ),
                            splashFactory: InkSparkle.splashFactory,
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.red[100]),
                        onPressed: () {
                          launchUrl(Uri.parse("ACC_QUESTIONFOURM".tr()));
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
                                          "assets/backgrounds/home_pressuretest.png"),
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
                                    "HOME_PRESSURE_TEST_TXT".tr(),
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
                  // bot left
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                      ),
                      width: bottomTwoCardWidth,
                      height: bottomTwoCardHeight,
                      child: ElevatedButton(
                        // 按鈕外觀設定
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
                  // bot right
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                      ),
                      width: bottomTwoCardWidth,
                      height: bottomTwoCardHeight,
                      child: ElevatedButton(
                        // 按鈕外觀設定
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
