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

                    int currentIndex = swiperController.index;
                    debugPrint(currentIndex.toString());
                    final String zhCardString =
                        cards[currentIndex]['zh'].toString();
                    // tts api
                    String taiText = await translate(zhCardString,"zh","tai");
                    try{
                      Text2Speech textToSpeech = Text2Speech();
                      await textToSpeech.connect(taiText, "tai");
                    }catch (e){
                      debugPrint("socket unreachable");
                    }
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
      "id": "plester"
    },
    {
      "urlImage": "assets/resource/phrases/medical/中醫.png",
      "zh": "中醫",
      "id": "Dokter tradisional Cina"
    },
    {
      "urlImage": "assets/resource/phrases/medical/便壺.png",
      "zh": "便壺",
      "id": "pispot"
    },
    {
      "urlImage": "assets/resource/phrases/medical/健保卡.png",
      "zh": "健保卡",
      "id": "Kartu asuransi kesehatan"
    },
    {
      "urlImage": "assets/resource/phrases/medical/免洗褲.png",
      "zh": "免洗褲",
      "id": "Celana sekali pakai"
    },
    {
      "urlImage": "assets/resource/phrases/medical/口罩.png",
      "zh": "口罩",
      "id": "masker"
    },
    {
      "urlImage": "assets/resource/phrases/medical/吃藥.png",
      "zh": "吃藥",
      "id": "Minum obot"
    },
    {
      "urlImage": "assets/resource/phrases/medical/噎到.png",
      "zh": "噎到",
      "id": "Tersedak"
    },
    {
      "urlImage": "assets/resource/phrases/medical/尿壺.png",
      "zh": "尿壺",
      "id": "tempolong"
    },
    {
      "urlImage": "assets/resource/phrases/medical/尿布.png",
      "zh": "尿布",
      "id": "popok"
    },
    {
      "urlImage": "assets/resource/phrases/medical/復健中心.png",
      "zh": "復健中心",
      "id": "pusat rehabilitasi"
    },
    {
      "urlImage": "assets/resource/phrases/medical/急診室.png",
      "zh": "急診室",
      "id": "Gawat darurat"
    },
    {
      "urlImage": "assets/resource/phrases/medical/打點滴.png",
      "zh": "打點滴",
      "id": "Infus"
    },
    {
      "urlImage": "assets/resource/phrases/medical/抬腿.png",
      "zh": "抬腿",
      "id": "angkat kaki"
    },
    {
      "urlImage": "assets/resource/phrases/medical/抽筋.png",
      "zh": "抽筋",
      "id": "Kram"
    },
    {
      "urlImage": "assets/resource/phrases/medical/拍痰.png",
      "zh": "拍痰",
      "id": "Menepuk Dahak"
    },
    {
      "urlImage": "assets/resource/phrases/medical/拍背.png",
      "zh": "拍背",
      "id": "tepuk punggung"
    },
    {
      "urlImage": "assets/resource/phrases/medical/拐杖.png",
      "zh": "拐杖",
      "id": "tongkat"
    },
    {
      "urlImage": "assets/resource/phrases/medical/拿藥.png",
      "zh": "拿藥",
      "id": "Mengambil Obat"
    },
    {
      "urlImage": "assets/resource/phrases/medical/按摩.png",
      "zh": "按摩",
      "id": "pijat"
    },
    {
      "urlImage": "assets/resource/phrases/medical/擦藥.png",
      "zh": "擦藥",
      "id": "Mengoles obat"
    },
    {
      "urlImage": "assets/resource/phrases/medical/救護車.png",
      "zh": "救護車",
      "id": "Mobil Ambulan"
    },
    {
      "urlImage": "assets/resource/phrases/medical/昏倒.png",
      "zh": "昏倒",
      "id": "Pingsan"
    },
    {
      "urlImage": "assets/resource/phrases/medical/測血糖.png",
      "zh": "測血糖",
      "id": "Mengukur Gula Darah"
    },
    {
      "urlImage": "assets/resource/phrases/medical/碘酒.png",
      "zh": "碘酒",
      "id": "Yodium"
    },
    {
      "urlImage": "assets/resource/phrases/medical/翻身.png",
      "zh": "翻身",
      "id": "balik badan"
    },
    {
      "urlImage": "assets/resource/phrases/medical/藥品.png",
      "zh": "藥品",
      "id": "Obat-obatan"
    },
    {
      "urlImage": "assets/resource/phrases/medical/跌倒.png",
      "zh": "跌倒",
      "id": "Jatuh"
    },
    {
      "urlImage": "assets/resource/phrases/medical/身分證.png",
      "zh": "身分證",
      "id": "KTP"
    },
    {
      "urlImage": "assets/resource/phrases/medical/身障證明.png",
      "zh": "身障證明",
      "id": "Kartu Orang Cacat"
    },
    {
      "urlImage": "assets/resource/phrases/medical/輪椅.png",
      "zh": "輪椅",
      "id": "kursi roda"
    },
    {
      "urlImage": "assets/resource/phrases/medical/醫院.png",
      "zh": "醫院",
      "id": "rumah sakit"
    },
    {
      "urlImage": "assets/resource/phrases/medical/重大傷病卡.png",
      "zh": "重大傷病卡",
      "id": "Kartu sakit cidera besar"
    },
    {
      "urlImage": "assets/resource/phrases/medical/量體溫.png",
      "zh": "量體溫",
      "id": "Mengukur suhu tubuh"
    },
    {
      "urlImage": "assets/resource/phrases/medical/骨折.png",
      "zh": "骨折",
      "id": "Patah Tulang"
    },
    {
      "urlImage": "assets/resource/phrases/medical/麻麻的.png",
      "zh": "麻麻的",
      "id": "Kesemutan"
    },
  ];
}
