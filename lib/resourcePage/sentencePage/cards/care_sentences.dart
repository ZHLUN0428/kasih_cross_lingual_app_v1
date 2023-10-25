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
  final List<Map<String, String>> cards = _buildCard();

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
                  onPressed: () async{
                    Text2Speech textToSpeech = Text2Speech();
                    int currentIndex = swiperController
                        .index;
                    debugPrint(currentIndex.toString());
                    final String zhCardString = cards[currentIndex]['zh'].toString();
                    // tts api
                    await textToSpeech
                        .connect(zhCardString, "zh");
                        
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
                  onPressed: () async{
                    Text2Speech textToSpeech = Text2Speech();
                    int currentIndex = swiperController
                        .index; 
                    debugPrint(currentIndex.toString());
                    final String idCardString = cards[currentIndex]['id'].toString();
                    // tts api
                  
                    await textToSpeech
                        .connect(idCardString, "id");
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
          ],
        ),
      ],
    );
  }
}

List<Map<String, String>> _buildCard() {
  return [
    {
      "urlImage": "assets/resource/sentences/medical/不舒服嗎.png",
      "zh": "不舒服嗎",
      "id": "Apakah anda badan tidak enak"
    },
    {
      "urlImage": "assets/resource/sentences/medical/今天吃藥了嗎.png",
      "zh": "今天吃藥了嗎",
      "id": "Apakah hari ini sudah minum obat"
    },
    {
      "urlImage": "assets/resource/sentences/medical/休息一下.png",
      "zh": "休息一下",
      "id": "Istirahat sebentar"
    },
    {
      "urlImage": "assets/resource/sentences/medical/你還好嗎.png",
      "zh": "你還好嗎",
      "id": "Apakah anda baik-baik saja"
    },
    {
      "urlImage": "assets/resource/sentences/medical/傷口還在痛嗎.png",
      "zh": "傷口還在痛嗎",
      "id": "Apakah lukanya masih sakit"
    },
    {
      "urlImage": "assets/resource/sentences/medical/受傷了嗎.png",
      "zh": "受傷了嗎",
      "id": "Apakah terluka"
    },
    {
      "urlImage": "assets/resource/sentences/medical/吃藥要配水喝.png",
      "zh": "吃藥要配水喝",
      "id": "Obat harus diminum dengan air"
    },
    {
      "urlImage": "assets/resource/sentences/medical/太硬了咬不動.png",
      "zh": "太硬了咬不動",
      "id": "Terlalu keras, tidak bisa digigit"
    },
    {
      "urlImage": "assets/resource/sentences/medical/希望去看醫生.png",
      "zh": "希望去看醫生",
      "id": "Ingin pergi ke dokter"
    },
    {
      "urlImage": "assets/resource/sentences/medical/我幫你擦點藥.png",
      "zh": "我幫你擦點藥",
      "id": "Saya bantu anda mengoleskan sedikit obat"
    },
    {
      "urlImage": "assets/resource/sentences/medical/擦一下止癢藥.png",
      "zh": "擦一下止癢藥",
      "id": "Oleskan obat anti gatal"
    },
    {
      "urlImage": "assets/resource/sentences/medical/被蚊蟲咬到了嗎.png",
      "zh": "被蚊蟲咬到了嗎",
      "id": "Apakah digigit nyamuk"
    },
    {
      "urlImage": "assets/resource/sentences/medical/要不要看醫生.png",
      "zh": "要不要看醫生",
      "id": "Mau ke dokter tidak"
    },
    {
      "urlImage": "assets/resource/sentences/medical/身體感到疲倦.png",
      "zh": "身體感到疲倦",
      "id": "Badan terasa lelah"
    },
    {
      "urlImage": "assets/resource/sentences/medical/麻煩帶我去看醫生.png",
      "zh": "麻煩帶我去看醫生",
      "id": "Tolong antar saya ke dokter"
    },
  ];
}
