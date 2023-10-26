import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:kasih_cross_lingual_app/functions/swipable_wordcard.dart';
import '../../../../controls/control_page_and_auth.dart';
import 'package:card_swiper/card_swiper.dart';

import '../../../../translationPage/mi2sApis/socket_tts.dart';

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
                  onPressed: () async {
                    Text2Speech textToSpeech = Text2Speech();
                    int currentIndex = swiperController.index;
                    debugPrint(currentIndex.toString());
                    final String zhCardString =
                        cards[currentIndex]['zh'].toString();
                    // tts api
                    await textToSpeech.connect(zhCardString, "zh");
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
                    Text2Speech textToSpeech = Text2Speech();
                    int currentIndex = swiperController.index;
                    debugPrint(currentIndex.toString());
                    final String idCardString =
                        cards[currentIndex]['id'].toString();
                    // tts api

                    await textToSpeech.connect(idCardString, "id");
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
                    Text2Speech textToSpeech = Text2Speech();
                    int currentIndex = swiperController.index;
                    debugPrint(currentIndex.toString());
                    final String zhCardString =
                        cards[currentIndex]['en'].toString();
                    // tts api
                    await textToSpeech.connect(zhCardString, "en");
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
                    Text2Speech textToSpeech = Text2Speech();
                    int currentIndex = swiperController.index;
                    debugPrint(currentIndex.toString());
                    final String zhCardString =
                        cards[currentIndex]['tai'].toString();
                    // tts api
                    await textToSpeech.connect(zhCardString, "tai");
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
}

List<Map<String, String>> _buildCard() {
  return [
    {
      "urlImage": "assets/resource/sentences/medical/不舒服嗎.png",
      "zh": "不舒服嗎",
      "id": "Apakah anda badan tidak enak",
      "en": "Do you feel unwell",
      "tai": "put kám hó-sè"
    },
    {
      "urlImage": "assets/resource/sentences/medical/今天吃藥了嗎.png",
      "zh": "今天吃藥了嗎",
      "id": "Apakah hari ini sudah minum obat",
      "en": "Has the patient taken medicine today",
      "tai": "kin-á-ji̍t kám tsia̍h io̍h-á--ah"
    },
    {
      "urlImage": "assets/resource/sentences/medical/休息一下.png",
      "zh": "休息一下",
      "id": "Istirahat sebentar",
      "en": "rest a while",
      "tai": "hioh-khùn tsi̍t-ē"
    },
    {
      "urlImage": "assets/resource/sentences/medical/你還好嗎.png",
      "zh": "你還好嗎",
      "id": "Apakah anda baik-baik saja",
      "en": "Are you alright",
      "tai": "lí kám hó-ka-tsài"
    },
    {
      "urlImage": "assets/resource/sentences/medical/傷口還在痛嗎.png",
      "zh": "傷口還在痛嗎",
      "id": "Apakah lukanya masih sakit",
      "en": "Does the wound still hurt",
      "tai": "khang-tshuì kám koh tī thiànn"
    },
    {
      "urlImage": "assets/resource/sentences/medical/受傷了嗎.png",
      "zh": "受傷了嗎",
      "id": "Apakah terluka",
      "en": "Are you hurt",
      "tai": "tio̍h-siong kám--ah"
    },
    {
      "urlImage": "assets/resource/sentences/medical/吃藥要配水喝.png",
      "zh": "吃藥要配水喝",
      "id": "Obat harus diminum dengan air",
      "en": "Take medicine with water",
      "tai": "tsia̍h io̍h-á beh phuè tsuí lim"
    },
    {
      "urlImage": "assets/resource/sentences/medical/太硬了咬不動.png",
      "zh": "太硬了咬不動",
      "id": "Terlalu keras, tidak bisa digigit",
      "en": "It's too hard, I can't chew it",
      "tai": "siunn ū ngē kā-bī tāng"
    },
    {
      "urlImage": "assets/resource/sentences/medical/希望去看醫生.png",
      "zh": "希望去看醫生",
      "id": "Ingin pergi ke dokter",
      "en": "I want to go to the doctor",
      "tai": "hi-bāng khì khàn-i-sing"
    },
    {
      "urlImage": "assets/resource/sentences/medical/我幫你擦點藥.png",
      "zh": "我幫你擦點藥",
      "id": "Saya bantu anda mengoleskan sedikit obat",
      "en": "I'll help you apply some medicine",
      "tai": "guá pang lí tshat tiám io̍h-á"
    },
    {
      "urlImage": "assets/resource/sentences/medical/擦一下止癢藥.png",
      "zh": "擦一下止癢藥",
      "id": "Oleskan obat anti gatal",
      "en": "Apply some anti-itch cream",
      "tai": "tshat tsi̍t-ē tsí-tsiūnn-io̍h"
    },
    {
      "urlImage": "assets/resource/sentences/medical/被蚊蟲咬到了嗎.png",
      "zh": "被蚊蟲咬到了嗎",
      "id": "Apakah digigit nyamuk",
      "en": "Have you been bitten by a mosquito",
      "tai": "kám hōo báng-thâng kā--tio̍h--ah"
    },
    {
      "urlImage": "assets/resource/sentences/medical/要不要看醫生.png",
      "zh": "要不要看醫生",
      "id": "Mau ke dokter tidak",
      "en": "Do you want to go to the doctor",
      "tai": "ài--bô khàn-i-sing"
    },
    {
      "urlImage": "assets/resource/sentences/medical/身體感到疲倦.png",
      "zh": "身體感到疲倦",
      "id": "Badan terasa lelah",
      "en": "I feel tired",
      "tai": "sin-thé kám--tio̍h thiám-thâu"
    },
    {
      "urlImage": "assets/resource/sentences/medical/麻煩帶我去看醫生.png",
      "zh": "麻煩帶我去看醫生",
      "id": "Tolong antar saya ke dokter",
      "en": "Please take me to see a doctor",
      "tai": "mâ-huân tshuà guá khì khàn-i-sing"
    },
  ];
}
