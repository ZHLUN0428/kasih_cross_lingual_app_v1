import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:kasih_cross_lingual_app/functions/swipable_wordcard.dart';
import '../../../../controls/control_page_and_auth.dart';
import 'package:card_swiper/card_swiper.dart';

import '../../../../translationPage/mi2sApis/socket_tts.dart';
import 'package:path/path.dart' as path;

class DailyPhrases extends StatefulWidget {
  const DailyPhrases({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;

  @override
  State<DailyPhrases> createState() => _DailyPhrasesState();
}

class _DailyPhrasesState extends State<DailyPhrases> {
  // TODO: data list storage
  final List<Map<String, String>> cards = [
    {"urlImage": "assets/resource/phrases/daily/u-bike.png"},
    {"urlImage": "assets/resource/phrases/daily/上廁所.png"},
    {"urlImage": "assets/resource/phrases/daily/上衣.png"},
    {"urlImage": "assets/resource/phrases/daily/下雨.png"},
    {"urlImage": "assets/resource/phrases/daily/保麗龍.png"},
    {"urlImage": "assets/resource/phrases/daily/內搭褲.png"},
    {"urlImage": "assets/resource/phrases/daily/內臟.png"},
    {"urlImage": "assets/resource/phrases/daily/內衣.png"},
    {"urlImage": "assets/resource/phrases/daily/公車.png"},
    {"urlImage": "assets/resource/phrases/daily/冰箱.png"},
    {"urlImage": "assets/resource/phrases/daily/冷.png"},
    {"urlImage": "assets/resource/phrases/daily/冷氣機.png"},
    {"urlImage": "assets/resource/phrases/daily/刷牙.png"},
    {"urlImage": "assets/resource/phrases/daily/剩菜剩飯.png"},
    {"urlImage": "assets/resource/phrases/daily/吸塵器.png"},
    {"urlImage": "assets/resource/phrases/daily/地震.png"},
    {"urlImage": "assets/resource/phrases/daily/垃圾袋.png"},
    {"urlImage": "assets/resource/phrases/daily/垃圾車.png"},
    {"urlImage": "assets/resource/phrases/daily/報警.png"},
    {"urlImage": "assets/resource/phrases/daily/塑膠瓶.png"},
    {"urlImage": "assets/resource/phrases/daily/大衣.png"},
    {"urlImage": "assets/resource/phrases/daily/失火.png"},
    {"urlImage": "assets/resource/phrases/daily/子母車.png"},
    {"urlImage": "assets/resource/phrases/daily/安全帽.png"},
    {"urlImage": "assets/resource/phrases/daily/客廳.png"},
    {"urlImage": "assets/resource/phrases/daily/小白菜.png"},
    {"urlImage": "assets/resource/phrases/daily/廢電線.png"},
    {"urlImage": "assets/resource/phrases/daily/微波爐.png"},
    {"urlImage": "assets/resource/phrases/daily/悠遊卡.png"},
    {"urlImage": "assets/resource/phrases/daily/手套.png"},
    {"urlImage": "assets/resource/phrases/daily/手錶.png"},
    {"urlImage": "assets/resource/phrases/daily/拖把.png"},
    {"urlImage": "assets/resource/phrases/daily/拖鞋.png"},
    {"urlImage": "assets/resource/phrases/daily/捷運.png"},
    {"urlImage": "assets/resource/phrases/daily/掃地機器人.png"},
    {"urlImage": "assets/resource/phrases/daily/掃把.png"},
    {"urlImage": "assets/resource/phrases/daily/掏耳朵.png"},
    {"urlImage": "assets/resource/phrases/daily/散步.png"},
    {"urlImage": "assets/resource/phrases/daily/果核.png"},
    {"urlImage": "assets/resource/phrases/daily/梳頭髮.png"},
    {"urlImage": "assets/resource/phrases/daily/毛巾.png"},
    {"urlImage": "assets/resource/phrases/daily/氣爆.png"},
    {"urlImage": "assets/resource/phrases/daily/水果皮.png"},
    {"urlImage": "assets/resource/phrases/daily/水桶.png"},
    {"urlImage": "assets/resource/phrases/daily/洋蔥.png"},
    {"urlImage": "assets/resource/phrases/daily/洗面乳.png"},
    {"urlImage": "assets/resource/phrases/daily/洗髮精.png"},
    {"urlImage": "assets/resource/phrases/daily/涼涼的.png"},
    {"urlImage": "assets/resource/phrases/daily/淹水.png"},
    {"urlImage": "assets/resource/phrases/daily/烘碗機.png"},
    {"urlImage": "assets/resource/phrases/daily/烤箱.png"},
    {"urlImage": "assets/resource/phrases/daily/熱.png"},
    {"urlImage": "assets/resource/phrases/daily/燈管.png"},
    {"urlImage": "assets/resource/phrases/daily/燕麥.png"},
    {"urlImage": "assets/resource/phrases/daily/牙刷.png"},
    {"urlImage": "assets/resource/phrases/daily/牙籤.png"},
    {"urlImage": "assets/resource/phrases/daily/牙膏.png"},
    {"urlImage": "assets/resource/phrases/daily/牛肉.png"},
    {"urlImage": "assets/resource/phrases/daily/玻璃.png"},
    {"urlImage": "assets/resource/phrases/daily/皮帶.png"},
    {"urlImage": "assets/resource/phrases/daily/短袖.png"},
    {"urlImage": "assets/resource/phrases/daily/社區中心.png"},
    {"urlImage": "assets/resource/phrases/daily/稀飯.png"},
    {"urlImage": "assets/resource/phrases/daily/空心菜.png"},
    {"urlImage": "assets/resource/phrases/daily/空氣清淨機.png"},
    {"urlImage": "assets/resource/phrases/daily/米酒.png"},
    {"urlImage": "assets/resource/phrases/daily/糖.png"},
    {"urlImage": "assets/resource/phrases/daily/紙.png"},
    {"urlImage": "assets/resource/phrases/daily/絲巾.png"},
    {"urlImage": "assets/resource/phrases/daily/繃帶.png"},
    {"urlImage": "assets/resource/phrases/daily/肥皂.png"},
    {"urlImage": "assets/resource/phrases/daily/臥室.png"},
    {"urlImage": "assets/resource/phrases/daily/舊衣回收.png"},
    {"urlImage": "assets/resource/phrases/daily/落葉.png"},
    {"urlImage": "assets/resource/phrases/daily/葡萄.png"},
    {"urlImage": "assets/resource/phrases/daily/衛生棉.png"},
    {"urlImage": "assets/resource/phrases/daily/衛生紙.png"},
    {"urlImage": "assets/resource/phrases/daily/褲子.png"},
    {"urlImage": "assets/resource/phrases/daily/襪子.png"},
    {"urlImage": "assets/resource/phrases/daily/襯衫.png"},
    {"urlImage": "assets/resource/phrases/daily/西瓜.png"},
    {"urlImage": "assets/resource/phrases/daily/計程車.png"},
    {"urlImage": "assets/resource/phrases/daily/豆漿.png"},
    {"urlImage": "assets/resource/phrases/daily/豬肉.png"},
    {"urlImage": "assets/resource/phrases/daily/農會.png"},
    {"urlImage": "assets/resource/phrases/daily/郵局.png"},
    {"urlImage": "assets/resource/phrases/daily/醬油.png"},
    {"urlImage": "assets/resource/phrases/daily/金針菇.png"},
    {"urlImage": "assets/resource/phrases/daily/鋁箔包.png"},
    {"urlImage": "assets/resource/phrases/daily/錢包.png"},
    {"urlImage": "assets/resource/phrases/daily/鐵鋁.png"},
    {"urlImage": "assets/resource/phrases/daily/長袖.png"},
    {"urlImage": "assets/resource/phrases/daily/除濕機.png"},
    {"urlImage": "assets/resource/phrases/daily/陽台.png"},
    {"urlImage": "assets/resource/phrases/daily/雞肉.png"},
    {"urlImage": "assets/resource/phrases/daily/雨衣.png"},
    {"urlImage": "assets/resource/phrases/daily/電池.png"},
    {"urlImage": "assets/resource/phrases/daily/面紙.png"},
    {"urlImage": "assets/resource/phrases/daily/鞋子.png"},
    {"urlImage": "assets/resource/phrases/daily/颱風.png"},
    {"urlImage": "assets/resource/phrases/daily/飯.png"},
    {"urlImage": "assets/resource/phrases/daily/飯廳.png"},
    {"urlImage": "assets/resource/phrases/daily/香菇.png"},
    {"urlImage": "assets/resource/phrases/daily/骨頭.png"},
    {"urlImage": "assets/resource/phrases/daily/高鐵.png"},
    {"urlImage": "assets/resource/phrases/daily/魚.png"},
    {"urlImage": "assets/resource/phrases/daily/鳳梨.png"},
    {"urlImage": "assets/resource/phrases/daily/鴨肉.png"},
    {"urlImage": "assets/resource/phrases/daily/鹽巴.png"},
    {"urlImage": "assets/resource/phrases/daily/麵.png"},
    {"urlImage": "assets/resource/phrases/daily/麵包.png"},
    {"urlImage": "assets/resource/phrases/daily/麻油.png"},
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
