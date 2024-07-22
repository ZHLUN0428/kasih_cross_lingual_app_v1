// ignore_for_file: unused_local_variable
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/resourcePage/caringTipsPage/book_selection.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controls/control_page_and_auth.dart';
import '../../functions/PDF_viewer_page.dart';
import 'package:kasih_cross_lingual_app/homePage/foodlayer.dart';

class CaringTips extends StatefulWidget {
  const CaringTips({super.key, required this.currentPage});

  final IndexControl currentPage;

  @override
  State<CaringTips> createState() => _CaringTipsState();
}

class _CaringTipsState extends State<CaringTips> {
  final double listMargin = 20.0;
  String woundCarePdf = "";
  String dailyCarePdf = "";

  @override
  void initState() {
    super.initState();
    fromAsset('assets/resource/daily_care.pdf', 'daily_care.pdf').then((f) {
      setState(() {
        woundCarePdf = f.path;
      });
    });
    fromAsset('assets/resource/wound_care.pdf', 'wound_care.pdf').then((f) {
      setState(() {
        dailyCarePdf = f.path;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // 你要用 text 的話用這個

    final double contextHeight = MediaQuery.of(context).size.height;

    final double contextWidth = MediaQuery.of(context).size.width;

    final double textScale = MediaQuery.of(context).textScaler.scale(1);

    // data list build in build widget, so it can update its translation after changing pages

    List<List<dynamic>> data = [
      [
        "RES_CARE_SKILLS".tr(),
        "assets/backgrounds/general_caring.png",
        () {
          // Widget widgetHolder = const PDFViewerPage(
          // pdfAssetPath: 'assets/resource/daily_care.pdf');
          Widget widgetHolder = PDFScreen(path: woundCarePdf);
          widget.currentPage.pagePush(context.widget, widgetHolder);
        }
      ],
      [
        "RES_CARE_DEMENPATIENTS".tr(),
        "assets/backgrounds/taking_care.png",
        () {
          Widget widgetHolder = BookSelect(currentPage: widget.currentPage);

          widget.currentPage.pagePush(context.widget, widgetHolder);
        }
      ],
      [
        "HOME_WOUND_CARE_TXT".tr(),
        "assets/backgrounds/wound_care.jpg",
        () {
          // Widget widgetHolder = const PDFViewerPage(
          //     pdfAssetPath: 'assets/resource/wound_care.pdf');
          Widget widgetHolder = PDFScreen(path: dailyCarePdf);
          widget.currentPage.pagePush(context.widget, widgetHolder);
        }
      ],
      // [
      //   "HOME_DISH_TXT".tr(),
      //   "assets/backgrounds/Home_dish.png",
      //   () async {
      //     // launchUrl(Uri.parse(
      //     //     "https://youtube.com/playlist?list=PLmBbXd6XQRljH5_XOTc9wH1lRvbC1OAP4&si=y2CKqCmTQ7ghvSdD"));
      //     Widget widgetHolder = FoodLayerPage(currentPage: widget.currentPage);
      //
      //     widget.currentPage.pagePush(context.widget, widgetHolder);
      //   }
      // ]
    ];

    List<Widget> body = [
      for (int i = 0; i < data.length; i++)
        Column(
          children: [
            InkWell(
              onTap: data[i][2],
              child: Stack(
                children: [
                  Container(
                    margin: const EdgeInsets.only(
                        bottom: 16.0), // card vertical spaces

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                          16.0), //round corner uses container to set

                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 1,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),

                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(16.0), // clip rounded corner

                      child: ColorFiltered(
                        colorFilter: const ColorFilter.mode(
                          Color.fromRGBO(
                              206, 59, 59, 0.3), // RGB color with 30% opacity

                          BlendMode
                              .srcOver, // This blend mode overlays the color
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(data[i][1]), // Image

                              fit: BoxFit.cover,
                            ),
                          ),

                          height: contextHeight * 0.15, // Card height
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    // Position a child widget in a stack

                    child: Center(
                      child: Text(
                        data[i][0],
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
          ],
        ),
    ];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          children: body,
        ),
      ),
    );
  }
}
