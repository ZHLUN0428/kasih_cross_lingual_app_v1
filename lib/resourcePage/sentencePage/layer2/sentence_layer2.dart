// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';

import 'package:easy_localization/easy_localization.dart';

import 'package:kasih_cross_lingual_app/resourcePage/phrasesPage/cards/care_phrases.dart';

import 'package:kasih_cross_lingual_app/resourcePage/phrasesPage/cards/daily_phrases.dart';

import '../../../controls/control_page_and_auth.dart';


class Sentence_layer2 extends StatefulWidget {
  const Sentence_layer2(
      {super.key, required this.currentPage, required this.category});

  final String category;
  final IndexControl currentPage;

  @override
  State<Sentence_layer2> createState() => _UsefulPhrasesState();
}

class _UsefulPhrasesState extends State<Sentence_layer2> {
  final double listMargin = 20.0;

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;

    final double contextWidth = MediaQuery.of(context).size.width;

    final double textScale = MediaQuery.of(context).textScaler.scale(1);

    // data list build in build widget, so it can update its translation after changing pages
    List<List<dynamic>> data=[];
    //phrase level 1
    if (widget.category == 'food') {
      data = [
        [
          "RES_SENTENCE_FOOD_CHINESE".tr(),
          "assets/backgrounds/daily_care.png",
              () {
            Widget itemHolder = CarePhrases(
              currentPage: widget.currentPage,
            );

            widget.currentPage.pagePush(context.widget, itemHolder);
          }
        ],
        [
          "RES_SENTENCE_FOOD_WEST".tr(),
          "assets/backgrounds/personal.png",
              () {
            Widget itemHolder = DailyPhrases(
              currentPage: widget.currentPage,
            );

            widget.currentPage.pagePush(context.widget, itemHolder);
          }
        ],
      ];
    } else {
      data = [
        [
          "RES_UESFUL_MEDICAL".tr(),
          "assets/backgrounds/daily_care.png",
              () {
            Widget itemHolder = CarePhrases(
              currentPage: widget.currentPage,
            );

            widget.currentPage.pagePush(context.widget, itemHolder);
          }
        ],
        [
          "RES_UESFUL_DAILY".tr(),
          "assets/backgrounds/personal.png",
              () {
            Widget itemHolder = DailyPhrases(
              currentPage: widget.currentPage,
            );

            widget.currentPage.pagePush(context.widget, itemHolder);
          }
        ],
      ];
    }

    // card build before return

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

