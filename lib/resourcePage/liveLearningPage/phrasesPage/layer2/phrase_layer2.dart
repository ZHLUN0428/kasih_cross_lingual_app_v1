// ignore_for_file: unused_local_variable

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../controls/control_page_and_auth.dart';
import '../cards/phrases.dart';


class Phrase_layer2 extends StatefulWidget {
  const Phrase_layer2({super.key, required this.currentPage, required this.category});

  final String category;
  final IndexControl currentPage;

  @override
  State<Phrase_layer2> createState() => _PhraseLayer2State();
}

class _PhraseLayer2State extends State<Phrase_layer2> {
  final double listMargin = 20.0;

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;

    final double contextWidth = MediaQuery.of(context).size.width;

    final double textScale = MediaQuery.of(context).textScaler.scale(1);

    final audioPlayer=AudioPlayer();

    // data list build in build widget, so it can update its translation after changing pages
    List<List<dynamic>> data = [];

    switch (widget.category) {
      case 'care':
        data = [
          [
            "RES_PHRASE_CARE_EQUIPMENT".tr(),
            "assets/backgrounds/phrase_background/care/medical_equipment.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'medical_equipment',
                audioPlayer: audioPlayer,
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_CARE_BEHAVIOR".tr(),
            "assets/backgrounds/phrase_background/care/nursing_activity.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'behavior',
                audioPlayer: audioPlayer,
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
        ];
      case 'food':
        data = [
          [
            "RES_PHRASE_FOOD_NUT".tr(),
            "assets/backgrounds/phrase_background/food/nuts.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'nut',
                audioPlayer: audioPlayer,
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_FOOD_OIL".tr(),
            "assets/backgrounds/phrase_background/food/oils.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'oil',
                audioPlayer: audioPlayer,
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_FOOD_SEASONING".tr(),
            "assets/backgrounds/phrase_background/food/seasonings.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'seasoning',
                audioPlayer: audioPlayer,
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_FOOD_FRUIT".tr(),
            "assets/backgrounds/phrase_background/food/fruits.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'fruit',
                audioPlayer: audioPlayer,
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_FOOD_DAIRY".tr(),
            "assets/backgrounds/phrase_background/food/dairy.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'dairy',
                audioPlayer: audioPlayer,
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_FOOD_BEAN".tr(),
            "assets/backgrounds/phrase_background/food/Beans, fish, eggs and meat.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'meat',
                audioPlayer: audioPlayer,
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_FOOD_VEG".tr(),
            "assets/backgrounds/phrase_background/food/vegetables.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'vegetable',
                audioPlayer: audioPlayer,
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_FOOD_GRAIN".tr(),
            "assets/backgrounds/phrase_background/food/grains.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'grain',
                audioPlayer: audioPlayer,
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_FOOD_DRINK".tr(),
            "assets/backgrounds/phrase_background/food/beverages.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'drink',
                audioPlayer: audioPlayer,
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
        ];
      case 'cloth':
        data = [
          [
            "RES_PHRASE_CLOTH_CLOTHING".tr(),
            "assets/backgrounds/phrase_background/cloth/cloth.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'cloth',
                audioPlayer: audioPlayer,
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_CLOTH_ACCESSORIES".tr(),
            "assets/backgrounds/phrase_background/cloth/accessories.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'accessory',
                audioPlayer: audioPlayer,
              );

              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
        ];
      case 'live':
        data = [
          [
            "RES_PHRASE_LIVE_FURNITURE".tr(),
            "assets/backgrounds/phrase_background/live/furniture.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'furniture',
                audioPlayer: audioPlayer,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_LIVE_SPACE".tr(),
            "assets/backgrounds/phrase_background/live/room.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'space',
                audioPlayer: audioPlayer,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_LIVE_HOUSEWARE".tr(),
            "assets/backgrounds/phrase_background/live/houseware.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'houseware',
                audioPlayer: audioPlayer,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
        ];
      case 'transportation':
        data = [
          [
            "RES_PHRASE_TRANSPORTATION_TRAFFIC".tr(),
            "assets/backgrounds/phrase_background/transportation/transport.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'traffic_tool',
                audioPlayer: audioPlayer,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_TRANSPORTATION_TOOL".tr(),
            "assets/backgrounds/phrase_background/transportation/travel_supplies.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'supply',
                audioPlayer: audioPlayer,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
        ];
      case 'education':
        data = [
          [
            "RES_PHRASE_EDU_TOOL".tr(),
            "assets/backgrounds/phrase_background/education/learning_tools.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'education_tool',
                audioPlayer: audioPlayer,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_EDU_MEASURE".tr(),
            "assets/backgrounds/phrase_background/education/educational facilities.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'education_measure',
                audioPlayer: audioPlayer,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
        ];
      case 'fun':
        data = [
          [
            "RES_PHRASE_FUN_ENTERTAINMENT".tr(),
            "assets/backgrounds/phrase_background/fun/leisure and entertainment.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'entertainment',
                audioPlayer: audioPlayer,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_FUN_SOCIAL".tr(),
            "assets/backgrounds/phrase_background/fun/social_event.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'social',
                audioPlayer: audioPlayer,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_FUN_SPORT".tr(),
            "assets/backgrounds/phrase_background/fun/sports.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'sport',
                audioPlayer: audioPlayer,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_FUN_FACILITIES".tr(),
            "assets/backgrounds/phrase_background/fun/entertainment facilities.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'facilities',
                audioPlayer: audioPlayer,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
        ];
      case 'other':
        data = [
          [
            "RES_PHRASE_OTHER".tr(),
            "assets/backgrounds/phrase_background/other/other.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'other',
                audioPlayer: audioPlayer,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_ITEM".tr(),
            "assets/backgrounds/phrase_background/other/things.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'item',
                audioPlayer: audioPlayer,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_INSTITUTION".tr(),
            "assets/backgrounds/phrase_background/other/institutions.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'institution',
                audioPlayer: audioPlayer,
              );
              widget.currentPage.pagePush(context.widget, itemHolder);
            }
          ],
          [
            "RES_PHRASE_CLIMATE".tr(),
            "assets/backgrounds/phrase_background/other/environment and climate.png",
            () {
              Widget itemHolder = Phrases(
                currentPage: widget.currentPage,
                category: 'climate',
                audioPlayer: audioPlayer,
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
