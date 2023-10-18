// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../controls/control_page_and_auth.dart';

import 'package:kasih_cross_lingual_app/resourcePage/usefulPage/daily_care_list.dart';
import 'package:kasih_cross_lingual_app/resourcePage/usefulPage/personal_list.dart';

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
          Widget itemHolder = DailyCareList(
            //TODO: SHOW PDF
            currentPage: widget.currentPage,
          );
          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
      [
        "RES_CARE_DEMENPATIENTS".tr(),
        "assets/backgrounds/taking_care.png",
        () {
          Widget itemHolder = PersonalList(
            currentPage: widget.currentPage,
          );
          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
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
                          height: 120, // Card height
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
      child: Column(
        children: body,
      ),
    );
  }
}
