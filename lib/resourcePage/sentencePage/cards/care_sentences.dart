// import 'dart:io';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/functions/swipable_wordcard.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:audioplayers/audioplayers.dart';

import 'card_function.dart';
import '../../../../controls/control_page_and_auth.dart';

class CareSentences extends StatefulWidget {
  const CareSentences({super.key, required this.currentPage});
  final IndexControl currentPage;

  @override
  State<CareSentences> createState() => _CareSentencesState();
}

class _CareSentencesState extends State<CareSentences> {
  // TODO: data list storage
  final List<Map<String, String>> cards = buildCareCard();

  //get current index
  final SwiperController swiperController = SwiperController();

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
          itemWidth: contextWidth * 0.80,
          itemHeight: contextHeight * 0.22,
          itemBuilder: (BuildContext context, int index) {
            return WordCard(urlImage: cards[index]['urlImage']!);
          },
          onIndexChanged: (index) => swiperController.index = index,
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
