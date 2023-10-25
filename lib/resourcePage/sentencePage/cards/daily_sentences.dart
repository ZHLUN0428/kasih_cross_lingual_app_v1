import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:kasih_cross_lingual_app/functions/swipable_wordcard.dart';
import '../../../../controls/control_page_and_auth.dart';
import 'package:card_swiper/card_swiper.dart';

import '../../../../translationPage/mi2sApis/socket_tts.dart';
import 'package:path/path.dart' as path;

class DailySentences extends StatefulWidget {
  const DailySentences({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;

  @override
  State<DailySentences> createState() => _DailySentencesState();
}

class _DailySentencesState extends State<DailySentences> {
  // TODO: data list storage
  final List<Map<String, String>> cards = [
    {"urlImage": "assets/resource/sentences/daily/你明白了嗎.png"},
    {"urlImage": "assets/resource/sentences/daily/你穿好衣服了嗎.png"},
    {"urlImage": "assets/resource/sentences/daily/到公園走走好了.png"},
    {"urlImage": "assets/resource/sentences/daily/去上洗手間.png"},
    {"urlImage": "assets/resource/sentences/daily/去哪裡了.png"},
    {"urlImage": "assets/resource/sentences/daily/可以幫忙一下嗎.png"},
    {"urlImage": "assets/resource/sentences/daily/可以幫忙倒杯水嗎.png"},
    {"urlImage": "assets/resource/sentences/daily/好的我先查地址.png"},
    {"urlImage": "assets/resource/sentences/daily/對這些都是我的.png"},
    {"urlImage": "assets/resource/sentences/daily/就在附近.png"},
    {"urlImage": "assets/resource/sentences/daily/已經吃過了.png"},
    {"urlImage": "assets/resource/sentences/daily/忘記帶錢了嗎.png"},
    {"urlImage": "assets/resource/sentences/daily/想出去散步嗎.png"},
    {"urlImage": "assets/resource/sentences/daily/想喝熱茶.png"},
    {"urlImage": "assets/resource/sentences/daily/我們回家拿.png"},
    {"urlImage": "assets/resource/sentences/daily/我們往後坐一點.png"},
    {"urlImage": "assets/resource/sentences/daily/我先去放水.png"},
    {"urlImage": "assets/resource/sentences/daily/我再調整一下.png"},
    {"urlImage": "assets/resource/sentences/daily/我去倒溫水.png"},
    {"urlImage": "assets/resource/sentences/daily/我明白了.png"},
    {"urlImage": "assets/resource/sentences/daily/挑選軟一點的食物.png"},
    {"urlImage": "assets/resource/sentences/daily/昨天睡得不好.png"},
    {"urlImage": "assets/resource/sentences/daily/是想睡覺嗎.png"},
    {"urlImage": "assets/resource/sentences/daily/有人在按門鈴.png"},
    {"urlImage": "assets/resource/sentences/daily/有點忙等我一下.png"},
    {"urlImage": "assets/resource/sentences/daily/水溫太燙了.png"},
    {"urlImage": "assets/resource/sentences/daily/沒問題.png"},
    {"urlImage": "assets/resource/sentences/daily/溫水還是冷水.png"},
    {"urlImage": "assets/resource/sentences/daily/現在想洗澡了.png"},
    {"urlImage": "assets/resource/sentences/daily/現在有空嗎.png"},
    {"urlImage": "assets/resource/sentences/daily/甚麼聲音.png"},
    {"urlImage": "assets/resource/sentences/daily/累了嗎.png"},
    {"urlImage": "assets/resource/sentences/daily/要喝溫水嗎.png"},
    {"urlImage": "assets/resource/sentences/daily/讓我想想.png"},
    {"urlImage": "assets/resource/sentences/daily/距離很遠嗎.png"},
    {"urlImage": "assets/resource/sentences/daily/這些是你的嗎.png"},
    {"urlImage": "assets/resource/sentences/daily/這是對的還是錯的.png"},
    {"urlImage": "assets/resource/sentences/daily/這樣夠了.png"},
    {"urlImage": "assets/resource/sentences/daily/還沒快好了.png"},
    {"urlImage": "assets/resource/sentences/daily/還要再加一點水嗎.png"},
    {"urlImage": "assets/resource/sentences/daily/靠電視太近了.png"},
  ];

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
