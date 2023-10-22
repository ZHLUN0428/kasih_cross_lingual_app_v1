import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:kasih_cross_lingual_app/resourcePage/usefulPage/wordCardPage/wordCard.dart';
import '../../../controls/control_page_and_auth.dart';
import 'package:card_swiper/card_swiper.dart';

import '../../../translationPage/mi2sApis/socket_tts.dart';
import 'package:path/path.dart' as path;

class SwipableCards extends StatefulWidget {
  const SwipableCards({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;

  @override
  State<SwipableCards> createState() => _SwipableCardsState();
}

class _SwipableCardsState extends State<SwipableCards> {
  // TODO: data list storage
  final List<Map<String, String>> cards = [
    {
      'urlImage': 'assets/resource/ok蹦.png',
    },
    {
      'urlImage': 'assets/resource/不舒服嗎.png',
    },
    {
      'urlImage': 'assets/resource/今天吃藥了嗎.png',
    },
    // Add more card data here
  ];

  //get current index
  SwiperController swiperController = SwiperController();

//swipable card, for more config chack out 'card_swiper' package
  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    final textToSpeech = Text2Speech();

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
          itemCount: cards.length,
          layout: SwiperLayout.STACK,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Column(
              children: [
                IconButton(
                  onPressed: () {
                    int currentIndex = swiperController
                        .index; //TODO: CAN'T GET THE CURRENT CARD'S INDEX
                    print(currentIndex);
                    final imageUrl = cards[currentIndex]['urlImage']!;
                    final fileNameWithoutExtension =
                        path.basenameWithoutExtension(imageUrl);
                    final chineseText =
                        fileNameWithoutExtension; // input zh text
                    const language = "zh";

                    // tts api
                    textToSpeech
                        .connect(chineseText, language)
                        .then((audioFilePath) {
                      print("生成的路徑：$audioFilePath");
                    }).catchError(
                      (error) {
                        // if error
                        print("TTS 合成失敗: $error");
                      },
                    );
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
                  onPressed: () {},
                  icon: const Icon(
                    Icons.volume_up,
                    color: Colors.red,
                    size: 36,
                  ),
                ),
                Text("TRANS_LANGUAGE_IDN".tr())
              ],
            ),
          ],
        ),
      ],
    );
  }
}
