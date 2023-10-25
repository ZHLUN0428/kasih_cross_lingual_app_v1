import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:kasih_cross_lingual_app/functions/swipable_wordcard.dart';
import '../../../../controls/control_page_and_auth.dart';
import 'package:card_swiper/card_swiper.dart';

import '../../../../translationPage/mi2sApis/socket_tts.dart';
import 'package:path/path.dart' as path;

class CarePhrases extends StatefulWidget {
  const CarePhrases({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;

  @override
  State<CarePhrases> createState() => _CarePhrasesState();
}

class _CarePhrasesState extends State<CarePhrases> {
  // TODO: data list storage
  final List<Map<String, String>> cards = _buildCard();

  //get current index
  SwiperController swiperController = SwiperController();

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

List<Map<String, String>> _buildCard() {
  return [
    {
      "urlImage": "assets/resource/phrases/medical/ok蹦.png",
      "zh": "ok蹦",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/中醫.png",
      "zh": "中醫",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/便壺.png",
      "zh": "便壺",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/健保卡.png",
      "zh": "健保卡",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/免洗褲.png",
      "zh": "免洗褲",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/口罩.png",
      "zh": "口罩",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/吃藥.png",
      "zh": "吃藥",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/噎到.png",
      "zh": "噎到",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/尿壺.png",
      "zh": "尿壺",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/尿布.png",
      "zh": "尿布",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/復健中心.png",
      "zh": "復健中心",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/急診室.png",
      "zh": "急診室",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/打點滴.png",
      "zh": "打點滴",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/抬腿.png",
      "zh": "抬腿",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/抽筋.png",
      "zh": "抽筋",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/拍痰.png",
      "zh": "拍痰",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/拍背.png",
      "zh": "拍背",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/拐杖.png",
      "zh": "拐杖",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/拿藥.png",
      "zh": "拿藥",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/按摩.png",
      "zh": "按摩",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/擦藥.png",
      "zh": "擦藥",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/救護車.png",
      "zh": "救護車",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/昏倒.png",
      "zh": "昏倒",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/測血糖.png",
      "zh": "測血糖",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/碘酒.png",
      "zh": "碘酒",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/翻身.png",
      "zh": "翻身",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/藥品.png",
      "zh": "藥品",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/跌倒.png",
      "zh": "跌倒",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/身分證.png",
      "zh": "身分證",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/身障證明.png",
      "zh": "身障證明",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/輪椅.png",
      "zh": "輪椅",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/醫院.png",
      "zh": "醫院",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/重大傷病卡.png",
      "zh": "重大傷病卡",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/量體溫.png",
      "zh": "量體溫",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/骨折.png",
      "zh": "骨折",
      "id": ""
    },
    {
      "urlImage": "assets/resource/phrases/medical/麻麻的.png",
      "zh": "麻麻的",
      "id": ""
    },
  ];
}
