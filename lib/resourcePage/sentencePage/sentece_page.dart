// ignore_for_file: unused_local_variable
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../controls/control_page_and_auth.dart';
import 'layer2/sentence_layer2.dart';

class Sentences extends StatefulWidget {
  const Sentences({super.key, required this.currentPage});

  final IndexControl currentPage;

  @override
  State<Sentences> createState() => _SentencesState();
}

class _SentencesState extends State<Sentences> {
  final double listMargin = 20.0;

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;

    final double contextWidth = MediaQuery.of(context).size.width;

    final double textScale = MediaQuery.of(context).textScaler.scale(1);

    // data list build in build widget, so it can update its translation after changing pages

    List<List<dynamic>> data = [
      [
        "RES_SENTENCE_CARE".tr(),
        "assets/backgrounds/daily_care.png",
            () {
          Widget itemHolder = Sentence_layer2(
            currentPage: widget.currentPage,
            category: 'care',
          );

          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
      [
        "RES_SENTENCE_FOOD".tr(),
        "assets/backgrounds/daily_care.png",
            () {
          Widget itemHolder = Sentence_layer2(
            currentPage: widget.currentPage,
            category: 'food',
          );

          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
      [
        "RES_SENTENCE_CLOTH".tr(),
        "assets/backgrounds/daily_care.png",
            () {
          Widget itemHolder = Sentence_layer2(
            currentPage: widget.currentPage,
            category: 'cloth',
          );

          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
      [
        "RES_SENTENCE_LIVE".tr(),
        "assets/backgrounds/daily_care.png",
            () {
          Widget itemHolder = Sentence_layer2(
            currentPage: widget.currentPage,
            category: 'live',
          );

          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
      [
        "RES_SENTENCE_TRANSPORTATION".tr(),
        "assets/backgrounds/daily_care.png",
            () {
          Widget itemHolder = Sentence_layer2(
            currentPage: widget.currentPage,
            category: 'transportation',
          );

          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
      [
        "RES_SENTENCE_EDU".tr(),
        "assets/backgrounds/daily_care.png",
            () {
          Widget itemHolder = Sentence_layer2(
            currentPage: widget.currentPage,
            category: 'education',
          );

          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
      [
        "RES_SENTENCE_FUN".tr(),
        "assets/backgrounds/daily_care.png",
            () {
          Widget itemHolder = Sentence_layer2(
            currentPage: widget.currentPage,
            category: 'fun',
          );

          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
      [
        "RES_SENTENCE_OTHER".tr(),
        "assets/backgrounds/daily_care.png",
            () {
          Widget itemHolder = Sentence_layer2(
            currentPage: widget.currentPage,
            category: 'other',
          );

          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
    ];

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
