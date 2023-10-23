import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:kasih_cross_lingual_app/functions/swipable_wordcard.dart';
import '../../../../controls/control_page_and_auth.dart';
import 'package:card_swiper/card_swiper.dart';

import '../../../../translationPage/mi2sApis/socket_tts.dart';
import 'package:path/path.dart' as path;

class CareSentences extends StatefulWidget {
  const CareSentences({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;

  @override
  State<CareSentences> createState() => _CareSentencesState();
}

class _CareSentencesState extends State<CareSentences> {
  // TODO: data list storage
  final List<Map<String, String>> cards = [
    {"urlImage": "assets/resource/sentences/medical/不舒服嗎.png"},
    {"urlImage": "assets/resource/sentences/medical/今天吃藥了嗎.png"},
    {"urlImage": "assets/resource/sentences/medical/休息一下.png"},
    {"urlImage": "assets/resource/sentences/medical/你還好嗎.png"},
    {"urlImage": "assets/resource/sentences/medical/傷口還在痛嗎.png"},
    {"urlImage": "assets/resource/sentences/medical/受傷了嗎.png"},
    {"urlImage": "assets/resource/sentences/medical/吃藥要配水喝.png"},
    {"urlImage": "assets/resource/sentences/medical/太硬了咬不動.png"},
    {"urlImage": "assets/resource/sentences/medical/希望去看醫生.png"},
    {"urlImage": "assets/resource/sentences/medical/我幫你擦點藥.png"},
    {"urlImage": "assets/resource/sentences/medical/擦一下止癢藥.png"},
    {"urlImage": "assets/resource/sentences/medical/被蚊蟲咬到了嗎.png"},
    {"urlImage": "assets/resource/sentences/medical/要不要看醫生.png"},
    {"urlImage": "assets/resource/sentences/medical/身體感到疲倦.png"},
    {"urlImage": "assets/resource/sentences/medical/麻煩帶我去看醫生.png"},
  ];

  //get current index
  final SwiperController swiperController = SwiperController();

//swipable card, for more config chack out 'card_swiper' package
  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    // final double textScale = MediaQuery.of(context).textScaler.scale(1);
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

                    debugPrint(currentIndex.toString());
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
                      debugPrint("生成的路徑：$audioFilePath");
                    }).catchError(
                      (error) {
                        // if error
                        debugPrint("TTS 合成失敗: $error");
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
