import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/functions/swipable_wordcard.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:audioplayers/audioplayers.dart';

import 'card_function.dart';
import '../../../../../controls/control_page_and_auth.dart';

class Phrases extends StatefulWidget {
  const Phrases({super.key, required this.currentPage, required this.category});
  final String category;
  final IndexControl currentPage;

  @override
  State<Phrases> createState() => _DailyPhrasesState();
}

class _DailyPhrasesState extends State<Phrases> {
  late List<Map<String, String>> cards;

  @override
  void initState() {
    super.initState();
    cards = buildCard()
        .where((card) => card['category'] == widget.category)
        .toList();
    print("cards length:${cards.length}");
  }

  // TODO: data list storage
  // final List<Map<String, String>> cards = buildDailyCard();

  //get current index
  SwiperController swiperController = SwiperController();

//swipable card, for more config chack out 'card_swiper' package
  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    // final double textScale = MediaQuery.of(context).textScaler.scale(1);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Swiper(
          controller: swiperController,
          onIndexChanged: (index) => swiperController.index = index,
          itemWidth: contextWidth * 0.80,
          itemHeight: contextHeight * 0.22,
          itemBuilder: (BuildContext context, int index) {
            return WordCard(urlImage: cards[index]['urlImage']!);
          },
          itemCount: cards.length,
          layout: SwiperLayout.STACK,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Column(
              children: [
                IconButton(
                  onPressed: () async {
                    playLanguageVoice("zh", swiperController.index);
                  },
                  icon: const Icon(
                    Icons.volume_up,
                    color: Colors.red,
                    size: 36,
                  ),
                ),
                Text("TRANS_LANGUAGE_ZH".tr())
              ],
            ),
            Column(
              children: [
                IconButton(
                  onPressed: () async {
                    playLanguageVoice("id", swiperController.index);
                  },
                  icon: const Icon(
                    Icons.volume_up,
                    color: Colors.red,
                    size: 36,
                  ),
                ),
                Text("TRANS_LANGUAGE_IDN".tr())
              ],
            ),
            Column(
              children: [
                IconButton(
                  onPressed: () async {
                    playLanguageVoice("en", swiperController.index);
                  },
                  icon: const Icon(
                    Icons.volume_up,
                    color: Colors.red,
                    size: 36,
                  ),
                ),
                Text("TRANS_LANGUAGE_EN".tr())
              ],
            ),
            Column(
              children: [
                IconButton(
                  onPressed: () async {
                    playLanguageVoice("tai", swiperController.index);
                  },
                  icon: const Icon(
                    Icons.volume_up,
                    color: Colors.red,
                    size: 36,
                  ),
                ),
                Text("TRANS_LANGUAGE_TAI".tr())
              ],
            ),
            // Column(
            //   children: [
            //     IconButton(
            //       onPressed: () async {
            //         playLanguageVoice("hakka", swiperController.index);
            //       },
            //       icon: const Icon(
            //         Icons.volume_up,
            //         color: Colors.red,
            //         size: 36,
            //       ),
            //     ),
            //     Text("TRANS_LANGUAGE_HAK".tr())
            //   ],
            // ),
          ],
        ),
      ],
    );
  }

  Future<void> playLanguageVoice(String language, int index) async {
    final audioPlayer = AudioPlayer();
    String path =
        cards[index]["${language}_voice"].toString().replaceAll("assets/", "");
    audioPlayer.play(AssetSource(path));
  }
}
