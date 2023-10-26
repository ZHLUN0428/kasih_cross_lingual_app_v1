import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:kasih_cross_lingual_app/functions/swipable_wordcard.dart';
import '../../../../controls/control_page_and_auth.dart';
import 'package:card_swiper/card_swiper.dart';

import '../../../../translationPage/mi2sApis/socket_tts.dart';
import '../../../translationPage/mi2sApis/translate.dart';
import '../../../controls/control_audio_transHistory.dart';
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
      "urlImage": "assets/resource/phrases/medical/ok蹦.png",
      "zh": "ok蹦",
      "id": "plester",
      "en": "band-aid",
      "tai": "ok蹦"
    },
    {
      "urlImage": "assets/resource/phrases/medical/中醫.png",
      "zh": "中醫",
      "id": "Dokter tradisional Cina",
      "en": "Chinese medicine clinic",
      "tai": "tiong-i"
    },
    {
      "urlImage": "assets/resource/phrases/medical/便壺.png",
      "zh": "便壺",
      "id": "pispot",
      "en": "bedpan",
      "tai": "piān hôo"
    },
    {
      "urlImage": "assets/resource/phrases/medical/健保卡.png",
      "zh": "健保卡",
      "id": "Kartu asuransi kesehatan",
      "en": "health insurance IC card",
      "tai": "kiān-pó-khah"
    },
    {
      "urlImage": "assets/resource/phrases/medical/免洗褲.png",
      "zh": "免洗褲",
      "id": "Celana sekali pakai",
      "en": "disposable underwear",
      "tai": "bián sé-khòo"
    },
    {
      "urlImage": "assets/resource/phrases/medical/口罩.png",
      "zh": "口罩",
      "id": "masker",
      "en": "mask",
      "tai": "tshuì-am"
    },
    {
      "urlImage": "assets/resource/phrases/medical/吃藥.png",
      "zh": "吃藥",
      "id": "Minum obot",
      "en": "take medicine",
      "tai": "tsia̍h io̍h-á"
    },
    {
      "urlImage": "assets/resource/phrases/medical/噎到.png",
      "zh": "噎到",
      "id": "Tersedak",
      "en": "choke",
      "tai": "uh kàu"
    },
    {
      "urlImage": "assets/resource/phrases/medical/尿壺.png",
      "zh": "尿壺",
      "id": "tempolong",
      "en": "urine bottle",
      "tai": "jiō-ôo"
    },
    {
      "urlImage": "assets/resource/phrases/medical/尿布.png",
      "zh": "尿布",
      "id": "popok",
      "en": "diaper",
      "tai": "jiō-phè-á"
    },
    {
      "urlImage": "assets/resource/phrases/medical/復健中心.png",
      "zh": "復健中心",
      "id": "pusat rehabilitasi",
      "en": "rehabilitation center",
      "tai": "ho̍k-kiān tiong-sim"
    },
    {
      "urlImage": "assets/resource/phrases/medical/急診室.png",
      "zh": "急診室",
      "id": "Gawat darurat",
      "en": "emergency room",
      "tai": "kip-tsín-sik"
    },
    {
      "urlImage": "assets/resource/phrases/medical/打點滴.png",
      "zh": "打點滴",
      "id": "Infus",
      "en": "have IV drip",
      "tai": "tiàu tuā-tâng"
    },
    {
      "urlImage": "assets/resource/phrases/medical/抬腿.png",
      "zh": "抬腿",
      "id": "angkat kaki",
      "en": "leg lift",
      "tai": "kng kha-thuí"
    },
    {
      "urlImage": "assets/resource/phrases/medical/抽筋.png",
      "zh": "抽筋",
      "id": "Kram",
      "en": "cramp",
      "tai": "kiù-kin"
    },
    {
      "urlImage": "assets/resource/phrases/medical/拍痰.png",
      "zh": "拍痰",
      "id": "Menepuk Dahak",
      "en": "Back patting(to remove phlegm)",
      "tai": "puānn thâm"
    },
    {
      "urlImage": "assets/resource/phrases/medical/拍背.png",
      "zh": "拍背",
      "id": "tepuk punggung",
      "en": "tap back",
      "tai": "puānn puē"
    },
    {
      "urlImage": "assets/resource/phrases/medical/拐杖.png",
      "zh": "拐杖",
      "id": "tongkat",
      "en": "crutch",
      "tai": "kuái-á"
    },
    {
      "urlImage": "assets/resource/phrases/medical/拿藥.png",
      "zh": "拿藥",
      "id": "Mengambil Obat",
      "en": "pick up medicine",
      "tai": "the̍h io̍h-á"
    },
    {
      "urlImage": "assets/resource/phrases/medical/按摩.png",
      "zh": "按摩",
      "id": "pijat",
      "en": "massage",
      "tai": "lia̍h-kin"
    },
    {
      "urlImage": "assets/resource/phrases/medical/擦藥.png",
      "zh": "擦藥",
      "id": "Mengoles obat",
      "en": "apply medicine",
      "tai": "tshat io̍h-á"
    },
    {
      "urlImage": "assets/resource/phrases/medical/救護車.png",
      "zh": "救護車",
      "id": "Mobil Ambulan",
      "en": "ambulance",
      "tai": "kiù-hōo-tshia"
    },
    {
      "urlImage": "assets/resource/phrases/medical/昏倒.png",
      "zh": "昏倒",
      "id": "Pingsan",
      "en": "faint",
      "tai": "hūn--khì"
    },
    {
      "urlImage": "assets/resource/phrases/medical/測血糖.png",
      "zh": "測血糖",
      "id": "Mengukur Gula Darah",
      "en": "measure blood sugar",
      "tai": "tshik hueh-thn̂g"
    },
    {
      "urlImage": "assets/resource/phrases/medical/碘酒.png",
      "zh": "碘酒",
      "id": "Yodium",
      "en": "iodine",
      "tai": "tián-tsiú"
    },
    {
      "urlImage": "assets/resource/phrases/medical/翻身.png",
      "zh": "翻身",
      "id": "balik badan",
      "en": "turn over",
      "tai": "huan-sin"
    },
    {
      "urlImage": "assets/resource/phrases/medical/藥品.png",
      "zh": "藥品",
      "id": "Obat-obatan",
      "en": "medicines",
      "tai": "io̍h-phín"
    },
    {
      "urlImage": "assets/resource/phrases/medical/跌倒.png",
      "zh": "跌倒",
      "id": "Jatuh",
      "en": "fall",
      "tai": "pua̍h-tó"
    },
    {
      "urlImage": "assets/resource/phrases/medical/身分證.png",
      "zh": "身分證",
      "id": "KTP",
      "en": "ID card",
      "tai": "sin-hūn-tsìng"
    },
    {
      "urlImage": "assets/resource/phrases/medical/身障證明.png",
      "zh": "身障證明",
      "id": "Kartu Orang Cacat",
      "en": "disability identification",
      "tai": "sin-tsiòng tsìng-bîng"
    },
    {
      "urlImage": "assets/resource/phrases/medical/輪椅.png",
      "zh": "輪椅",
      "id": "kursi roda",
      "en": "wheelchair",
      "tai": "lûn-í"
    },
    {
      "urlImage": "assets/resource/phrases/medical/醫院.png",
      "zh": "醫院",
      "id": "rumah sakit",
      "en": "hospital",
      "tai": "pēnn-īnn"
    },
    {
      "urlImage": "assets/resource/phrases/medical/重大傷病卡.png",
      "zh": "重大傷病卡",
      "id": "Kartu sakit cidera besar",
      "en": "severe illness card",
      "tai": "tiōng-tāi siong-pēnn-kha̍h"
    },
    {
      "urlImage": "assets/resource/phrases/medical/量體溫.png",
      "zh": "量體溫",
      "id": "Mengukur suhu tubuh",
      "en": "take one's temperature",
      "tai": "niû thé-un"
    },
    {
      "urlImage": "assets/resource/phrases/medical/骨折.png",
      "zh": "骨折",
      "id": "Patah Tulang",
      "en": "broken bone",
      "tai": "kut-tsi̍h"
    },
    {
      "urlImage": "assets/resource/phrases/medical/麻麻的.png",
      "zh": "麻麻的",
      "id": "Kesemutan",
      "en": "numb",
      "tai": "bâ-bâ ê"
    },
  ];
}
