// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/functions/play_language_voice.dart';

import '../../../../controls/control_page_and_auth.dart';

import '../cards/sentences.dart';


class Sentence_layer2 extends StatefulWidget {
  const Sentence_layer2(
      {super.key, required this.currentPage, required this.category});

  final String category;
  final IndexControl currentPage;

  @override
  State<Sentence_layer2> createState() => _SentenceLayer2State();
}

class _SentenceLayer2State extends State<Sentence_layer2> {
  final double listMargin = 20.0;

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;

    final double contextWidth = MediaQuery.of(context).size.width;

    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    final audioPlayer = AudioPlayerService();

    // data list build in build widget, so it can update its translation after changing pages
    List<List<dynamic>> data = [];
    //phrase level 1
    switch (widget.category) {
      case 'care':
        data = [
          [
            "RES_SENTENCE_CARE_CONDITION".tr(),
            "assets/backgrounds/sentence_background/care/discomfort.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'condition',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_SENTENCE_CARE_BEHAVIOR".tr(),
            "assets/backgrounds/sentence_background/care/medical_activities.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'behavior_inquiry',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_SENTENCE_CARE_GUIDE".tr(),
            "assets/backgrounds/sentence_background/care/caring_instruction.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'guide',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
        ];
      case 'food':
        data = [
          [
            "RES_SENTENCE_FOOD_RESTAURANT".tr(),
            "assets/backgrounds/sentence_background/food/restaurant.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'restaurant',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_SENTENCE_FOOD_MARKET".tr(),
            "assets/backgrounds/sentence_background/food/market.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'market',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_SENTENCE_FOOD_DAILY".tr(),
            "assets/backgrounds/sentence_background/food/daily_food.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'daily',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_SENTENCE_FOOD_CULINARY".tr(),
            "assets/backgrounds/sentence_background/food/cooking.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'cooking',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
        ];
      case 'cloth':
        data = [
          [
            "RES_SENTENCE_WEARING".tr(),
            "assets/backgrounds/sentence_background/cloth/wearing.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'wearing',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_SENTENCE_CLOTH_WASHING".tr(),
            "assets/backgrounds/sentence_background/cloth/washing.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'washing',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_SENTENCE_CLOTH_SHOPPING".tr(),
            "assets/backgrounds/sentence_background/cloth/shopping.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'shopping',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
        ];
      case 'live':
        data = [
          [
            "RES_SENTENCE_LIVE_EVERYDAY".tr(),
            "assets/backgrounds/sentence_background/live/daily_life.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'everyday',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_SENTENCE_LIVE_ENVIRONMENT".tr(),
            "assets/backgrounds/sentence_background/live/living_environment.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'environment',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_SENTENCE_LIVE_FAMILY".tr(),
            "assets/backgrounds/sentence_background/live/family_interaction.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'family',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_SENTENCE_LIVE_NEIGHBORHOOD".tr(),
            "assets/backgrounds/sentence_background/live/neighbour.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'neighborhood',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
        ];
      case 'transportation':
        data = [
          [
            "RES_SENTENCE_TRANSPORTATION_ACTIVITY".tr(),
            "assets/backgrounds/sentence_background/transportation/outdoor_activity.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'activity',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_SENTENCE_TRANSPORTATION_VEHICLE".tr(),
            "assets/backgrounds/sentence_background/transportation/transport_tool.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'vehicle',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
        ];
      case 'education':
        data = [
          [
            "RES_SENTENCE_MENTALHEALTH".tr(),
            "assets/backgrounds/sentence_background/education/emotional_support.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'mental_health',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_SENTENCE_EDU_HOBBIES".tr(),
            "assets/backgrounds/sentence_background/education/hobby.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'hobbies',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
        ];
      case 'fun':
        data = [
          [
            "RES_SENTENCE_FUN_LEISURE".tr(),
            "assets/backgrounds/sentence_background/fun/entertainment activities.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'leisure',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_SENTENCE_FUN_SOCIAL".tr(),
            "assets/backgrounds/sentence_background/fun/social_activity.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'social',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_SENTENCE_FUN_SPORTS".tr(),
            "assets/backgrounds/sentence_background/fun/sports.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'sports',
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
        ];
      case 'other':
        data = [
          [
            "RES_SENTENCE_OTHER".tr(),
            "assets/backgrounds/sentence_background/other/others.png",
            () {
              Widget itemHolder = Sentences(
                currentPage: widget.currentPage,
                audioPlayerService:audioPlayer,
                category: 'sentence_other',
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
