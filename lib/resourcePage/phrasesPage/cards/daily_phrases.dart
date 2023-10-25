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
      "urlImage": "assets/resource/phrases/daily/u-bike.png",
      "zh": "ubike",
      "id": "Sepeda Ubike"
    },
    {
      "urlImage": "assets/resource/phrases/daily/上廁所.png",
      "zh": "上廁所",
      "id": "ke WC"
    },
    {
      "urlImage": "assets/resource/phrases/daily/上衣.png",
      "zh": "上衣",
      "id": "blouse"
    },
    {
      "urlImage": "assets/resource/phrases/daily/下雨.png",
      "zh": "下雨",
      "id": "Turun hujan"
    },
    {
      "urlImage": "assets/resource/phrases/daily/保麗龍.png",
      "zh": "保麗龍",
      "id": "styrofoam"
    },
    {
      "urlImage": "assets/resource/phrases/daily/內搭褲.png",
      "zh": "內搭褲",
      "id": "Celana legging"
    },
    {
      "urlImage": "assets/resource/phrases/daily/內臟.png",
      "zh": "內臟",
      "id": "Organ dalam"
    },
    {
      "urlImage": "assets/resource/phrases/daily/內衣.png",
      "zh": "內衣",
      "id": "pakaian dalam"
    },
    {
      "urlImage": "assets/resource/phrases/daily/公車.png",
      "zh": "公車",
      "id": "bus"
    },
    {
      "urlImage": "assets/resource/phrases/daily/冰箱.png",
      "zh": "冰箱",
      "id": "Kulkas"
    },
    {
      "urlImage": "assets/resource/phrases/daily/冷.png",
      "zh": "冷",
      "id": "dingin"
    },
    {
      "urlImage": "assets/resource/phrases/daily/冷氣機.png",
      "zh": "冷氣機",
      "id": "AC"
    },
    {
      "urlImage": "assets/resource/phrases/daily/刷牙.png",
      "zh": "刷牙",
      "id": "sikat gigi"
    },
    {
      "urlImage": "assets/resource/phrases/daily/剩菜剩飯.png",
      "zh": "剩菜剩飯",
      "id": "Sisa sayur dan nasi"
    },
    {
      "urlImage": "assets/resource/phrases/daily/吸塵器.png",
      "zh": "吸塵器",
      "id": "Mesin penyedot debu"
    },
    {
      "urlImage": "assets/resource/phrases/daily/地震.png",
      "zh": "地震",
      "id": "Gempa bumi"
    },
    {
      "urlImage": "assets/resource/phrases/daily/垃圾袋.png",
      "zh": "垃圾袋",
      "id": "plastik sampah"
    },
    {
      "urlImage": "assets/resource/phrases/daily/垃圾車.png",
      "zh": "垃圾車",
      "id": "Mobil Sampah"
    },
    {
      "urlImage": "assets/resource/phrases/daily/報警.png",
      "zh": "報警",
      "id": "Lapor Polisi"
    },
    {
      "urlImage": "assets/resource/phrases/daily/塑膠瓶.png",
      "zh": "塑膠瓶",
      "id": "botol plastik"
    },
    {
      "urlImage": "assets/resource/phrases/daily/大衣.png",
      "zh": "大衣",
      "id": "Mantel"
    },
    {
      "urlImage": "assets/resource/phrases/daily/失火.png",
      "zh": "失火",
      "id": "Kebakaran"
    },
    {
      "urlImage": "assets/resource/phrases/daily/子母車.png",
      "zh": "子母車",
      "id": "Gerobak sampah"
    },
    {
      "urlImage": "assets/resource/phrases/daily/安全帽.png",
      "zh": "安全帽",
      "id": "Helm"
    },
    {
      "urlImage": "assets/resource/phrases/daily/客廳.png",
      "zh": "客廳",
      "id": "Ruang tamu"
    },
    {
      "urlImage": "assets/resource/phrases/daily/小白菜.png",
      "zh": "小白菜",
      "id": "Kubis Cina"
    },
    {
      "urlImage": "assets/resource/phrases/daily/廢電線.png",
      "zh": "廢電線",
      "id": "Kabel Bekas"
    },
    {
      "urlImage": "assets/resource/phrases/daily/微波爐.png",
      "zh": "微波爐",
      "id": "Microwave"
    },
    {
      "urlImage": "assets/resource/phrases/daily/悠遊卡.png",
      "zh": "悠遊卡",
      "id": "easycard"
    },
    {
      "urlImage": "assets/resource/phrases/daily/手套.png",
      "zh": "手套",
      "id": "saruang tangan"
    },
    {
      "urlImage": "assets/resource/phrases/daily/手錶.png",
      "zh": "手錶",
      "id": "jam tangan"
    },
    {
      "urlImage": "assets/resource/phrases/daily/拖把.png",
      "zh": "拖把",
      "id": "sapu pel"
    },
    {
      "urlImage": "assets/resource/phrases/daily/拖鞋.png",
      "zh": "拖鞋",
      "id": "Sandal"
    },
    {
      "urlImage": "assets/resource/phrases/daily/捷運.png",
      "zh": "捷運",
      "id": "MRT"
    },
    {
      "urlImage": "assets/resource/phrases/daily/掃地機器人.png",
      "zh": "掃地機器人",
      "id": "Robot penyapu"
    },
    {
      "urlImage": "assets/resource/phrases/daily/掃把.png",
      "zh": "掃把",
      "id": "Sapu"
    },
    {
      "urlImage": "assets/resource/phrases/daily/掏耳朵.png",
      "zh": "掏耳朵",
      "id": "Membersihkan Telinga"
    },
    {
      "urlImage": "assets/resource/phrases/daily/散步.png",
      "zh": "散步",
      "id": "jalan jalan"
    },
    {
      "urlImage": "assets/resource/phrases/daily/果核.png",
      "zh": "果核",
      "id": "Biji buah"
    },
    {
      "urlImage": "assets/resource/phrases/daily/梳頭髮.png",
      "zh": "梳頭髮",
      "id": "Menyisir rambut"
    },
    {
      "urlImage": "assets/resource/phrases/daily/毛巾.png",
      "zh": "毛巾",
      "id": "handuk"
    },
    {
      "urlImage": "assets/resource/phrases/daily/氣爆.png",
      "zh": "氣爆",
      "id": "Ledakan gas"
    },
    {
      "urlImage": "assets/resource/phrases/daily/水果皮.png",
      "zh": "水果皮",
      "id": "kulit buah"
    },
    {
      "urlImage": "assets/resource/phrases/daily/水桶.png",
      "zh": "水桶",
      "id": "ember"
    },
    {
      "urlImage": "assets/resource/phrases/daily/洋蔥.png",
      "zh": "洋蔥",
      "id": "Bawang Bombay"
    },
    {
      "urlImage": "assets/resource/phrases/daily/洗面乳.png",
      "zh": "洗面乳",
      "id": "Sabun pembersih muka"
    },
    {
      "urlImage": "assets/resource/phrases/daily/洗髮精.png",
      "zh": "洗髮精",
      "id": "sampo"
    },
    {
      "urlImage": "assets/resource/phrases/daily/涼涼的.png",
      "zh": "涼涼的",
      "id": "Rasa sejuk"
    },
    {
      "urlImage": "assets/resource/phrases/daily/淹水.png",
      "zh": "淹水",
      "id": "Banjir"
    },
    {
      "urlImage": "assets/resource/phrases/daily/烘碗機.png",
      "zh": "烘碗機",
      "id": "Mesin Pengering Mangkuk"
    },
    {
      "urlImage": "assets/resource/phrases/daily/烤箱.png",
      "zh": "烤箱",
      "id": "Pemanggang"
    },
    {
      "urlImage": "assets/resource/phrases/daily/熱.png",
      "zh": "熱",
      "id": "panas"
    },
    {
      "urlImage": "assets/resource/phrases/daily/燈管.png",
      "zh": "燈管",
      "id": "Lampu neon"
    },
    {
      "urlImage": "assets/resource/phrases/daily/燕麥.png",
      "zh": "燕麥",
      "id": "Oatmeal"
    },
    {
      "urlImage": "assets/resource/phrases/daily/牙刷.png",
      "zh": "牙刷",
      "id": "sikat gigi"
    },
    {
      "urlImage": "assets/resource/phrases/daily/牙籤.png",
      "zh": "牙籤",
      "id": "Tusuk gigi"
    },
    {
      "urlImage": "assets/resource/phrases/daily/牙膏.png",
      "zh": "牙膏",
      "id": "pasta gigi"
    },
    {
      "urlImage": "assets/resource/phrases/daily/牛肉.png",
      "zh": "牛肉",
      "id": "daging sapi"
    },
    {
      "urlImage": "assets/resource/phrases/daily/玻璃.png",
      "zh": "玻璃",
      "id": "kaca"
    },
    {
      "urlImage": "assets/resource/phrases/daily/皮帶.png",
      "zh": "皮帶",
      "id": "Tali pinggang"
    },
    {
      "urlImage": "assets/resource/phrases/daily/短袖.png",
      "zh": "短袖",
      "id": "Lengan Pendek"
    },
    {
      "urlImage": "assets/resource/phrases/daily/社區中心.png",
      "zh": "社區中心",
      "id": "Pusat komunitas"
    },
    {
      "urlImage": "assets/resource/phrases/daily/稀飯.png",
      "zh": "稀飯",
      "id": "Bubur"
    },
    {
      "urlImage": "assets/resource/phrases/daily/空心菜.png",
      "zh": "空心菜",
      "id": "Kangkung"
    },
    {
      "urlImage": "assets/resource/phrases/daily/空氣清淨機.png",
      "zh": "空氣清淨機",
      "id": "Mesin pembersih udara"
    },
    {
      "urlImage": "assets/resource/phrases/daily/米酒.png",
      "zh": "米酒",
      "id": "Arak beras"
    },
    {
      "urlImage": "assets/resource/phrases/daily/糖.png",
      "zh": "糖",
      "id": "Gula"
    },
    {
      "urlImage": "assets/resource/phrases/daily/紙.png",
      "zh": "紙",
      "id": "kertas"
    },
    {
      "urlImage": "assets/resource/phrases/daily/絲巾.png",
      "zh": "絲巾",
      "id": "Syal"
    },
    {
      "urlImage": "assets/resource/phrases/daily/繃帶.png",
      "zh": "繃帶",
      "id": "Perban"
    },
    {
      "urlImage": "assets/resource/phrases/daily/肥皂.png",
      "zh": "肥皂",
      "id": "sabun"
    },
    {
      "urlImage": "assets/resource/phrases/daily/臥室.png",
      "zh": "臥室",
      "id": "Kamar tidur"
    },
    {
      "urlImage": "assets/resource/phrases/daily/舊衣回收.png",
      "zh": "舊衣回收",
      "id": "Daur Ulang Pakaian Lama"
    },
    {
      "urlImage": "assets/resource/phrases/daily/落葉.png",
      "zh": "落葉",
      "id": "Daun Gugur"
    },
    {
      "urlImage": "assets/resource/phrases/daily/葡萄.png",
      "zh": "葡萄",
      "id": "Anggur"
    },
    {
      "urlImage": "assets/resource/phrases/daily/衛生棉.png",
      "zh": "衛生棉",
      "id": "Pembalut"
    },
    {
      "urlImage": "assets/resource/phrases/daily/衛生紙.png",
      "zh": "衛生紙",
      "id": "tissue"
    },
    {
      "urlImage": "assets/resource/phrases/daily/褲子.png",
      "zh": "褲子",
      "id": "celana"
    },
    {
      "urlImage": "assets/resource/phrases/daily/襪子.png",
      "zh": "襪子",
      "id": "kaos kaki"
    },
    {
      "urlImage": "assets/resource/phrases/daily/襯衫.png",
      "zh": "襯衫",
      "id": "Kemeja"
    },
    {
      "urlImage": "assets/resource/phrases/daily/西瓜.png",
      "zh": "西瓜",
      "id": "Semangka"
    },
    {
      "urlImage": "assets/resource/phrases/daily/計程車.png",
      "zh": "計程車",
      "id": "taxi"
    },
    {
      "urlImage": "assets/resource/phrases/daily/豆漿.png",
      "zh": "豆漿",
      "id": "Susu Kacang"
    },
    {
      "urlImage": "assets/resource/phrases/daily/豬肉.png",
      "zh": "豬肉",
      "id": "danging babi"
    },
    {
      "urlImage": "assets/resource/phrases/daily/農會.png",
      "zh": "農會",
      "id": "Asosiasi pertanian"
    },
    {
      "urlImage": "assets/resource/phrases/daily/郵局.png",
      "zh": "郵局",
      "id": "Kantor pos"
    },
    {
      "urlImage": "assets/resource/phrases/daily/醬油.png",
      "zh": "醬油",
      "id": "Kecap"
    },
    {
      "urlImage": "assets/resource/phrases/daily/金針菇.png",
      "zh": "金針菇",
      "id": "Jamur enoki"
    },
    {
      "urlImage": "assets/resource/phrases/daily/鋁箔包.png",
      "zh": "鋁箔包",
      "id": "Tetra pak"
    },
    {
      "urlImage": "assets/resource/phrases/daily/錢包.png",
      "zh": "錢包",
      "id": "Dompet"
    },
    {
      "urlImage": "assets/resource/phrases/daily/鐵鋁.png",
      "zh": "鐵鋁",
      "id": "Aluminium"
    },
    {
      "urlImage": "assets/resource/phrases/daily/長袖.png",
      "zh": "長袖",
      "id": "Lengan Panjang"
    },
    {
      "urlImage": "assets/resource/phrases/daily/除濕機.png",
      "zh": "除濕機",
      "id": "Mesin pengering udara"
    },
    {
      "urlImage": "assets/resource/phrases/daily/陽台.png",
      "zh": "陽台",
      "id": "Balkon"
    },
    {
      "urlImage": "assets/resource/phrases/daily/雞肉.png",
      "zh": "雞肉",
      "id": "Daging ayam"
    },
    {
      "urlImage": "assets/resource/phrases/daily/雨衣.png",
      "zh": "雨衣",
      "id": "Baju Hujan"
    },
    {
      "urlImage": "assets/resource/phrases/daily/電池.png",
      "zh": "電池",
      "id": "Baterai"
    },
    {
      "urlImage": "assets/resource/phrases/daily/面紙.png",
      "zh": "面紙",
      "id": "Tisu wajah"
    },
    {
      "urlImage": "assets/resource/phrases/daily/鞋子.png",
      "zh": "鞋子",
      "id": "sepatu"
    },
    {
      "urlImage": "assets/resource/phrases/daily/颱風.png",
      "zh": "颱風",
      "id": "Angin topan"
    },
    {
      "urlImage": "assets/resource/phrases/daily/飯.png",
      "zh": "飯",
      "id": "nasi"
    },
    {
      "urlImage": "assets/resource/phrases/daily/飯廳.png",
      "zh": "飯廳",
      "id": "Ruang makan"
    },
    {
      "urlImage": "assets/resource/phrases/daily/香菇.png",
      "zh": "香菇",
      "id": "Jamur"
    },
    {
      "urlImage": "assets/resource/phrases/daily/骨頭.png",
      "zh": "骨頭",
      "id": "tulang"
    },
    {
      "urlImage": "assets/resource/phrases/daily/高鐵.png",
      "zh": "高鐵",
      "id": "High Speed Rail"
    },
    {
      "urlImage": "assets/resource/phrases/daily/魚.png",
      "zh": "魚",
      "id": "ikan"
    },
    {
      "urlImage": "assets/resource/phrases/daily/鳳梨.png",
      "zh": "鳳梨",
      "id": "nanas"
    },
    {
      "urlImage": "assets/resource/phrases/daily/鴨肉.png",
      "zh": "鴨肉",
      "id": "Daging Bebek"
    },
    {
      "urlImage": "assets/resource/phrases/daily/鹽巴.png",
      "zh": "鹽巴",
      "id": "Garam"
    },
    {"urlImage": "assets/resource/phrases/daily/麵.png", "zh": "麵", "id": "mie"},
    {
      "urlImage": "assets/resource/phrases/daily/麵包.png",
      "zh": "麵包",
      "id": "Roti"
    },
    {
      "urlImage": "assets/resource/phrases/daily/麻油.png",
      "zh": "麻油",
      "id": "Minyak wijen"
    },
  ];
}
