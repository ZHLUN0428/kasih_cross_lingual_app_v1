import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:kasih_cross_lingual_app/functions/swipable_wordcard.dart';
import '../../../../controls/control_page_and_auth.dart';
import 'package:card_swiper/card_swiper.dart';

import '../../../../translationPage/mi2sApis/socket_tts.dart';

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
      "urlImage": "assets/resource/phrases/daily/u-bike.png",
      "zh": "ubike",
      "id": "Sepeda Ubike",
      "en": "ubike",
      "tai": "ubike"
    },
    {
      "urlImage": "assets/resource/phrases/daily/上廁所.png",
      "zh": "上廁所",
      "id": "ke WC",
      "en": "go to the toilet",
      "tai": "tsáu-tāng"
    },
    {
      "urlImage": "assets/resource/phrases/daily/上衣.png",
      "zh": "上衣",
      "id": "blouse",
      "en": "clothes",
      "tai": "sann"
    },
    {
      "urlImage": "assets/resource/phrases/daily/下雨.png",
      "zh": "下雨",
      "id": "Turun hujan",
      "en": "rain",
      "tai": "lo̍h-hōo"
    },
    {
      "urlImage": "assets/resource/phrases/daily/保麗龍.png",
      "zh": "保麗龍",
      "id": "styrofoam",
      "en": "styrofoam",
      "tai": "pó-lê-liông"
    },
    {
      "urlImage": "assets/resource/phrases/daily/內搭褲.png",
      "zh": "內搭褲",
      "id": "Celana legging",
      "en": "leggings",
      "tai": "luē-tah-khòo"
    },
    {
      "urlImage": "assets/resource/phrases/daily/內臟.png",
      "zh": "內臟",
      "id": "Organ dalam",
      "en": "offal",
      "tai": "pak-lāi"
    },
    {
      "urlImage": "assets/resource/phrases/daily/內衣.png",
      "zh": "內衣",
      "id": "pakaian dalam",
      "en": "underwear",
      "tai": "lāi-sann"
    },
    {
      "urlImage": "assets/resource/phrases/daily/公車.png",
      "zh": "公車",
      "id": "bus",
      "en": "bus",
      "tai": "kong-tshia"
    },
    {
      "urlImage": "assets/resource/phrases/daily/冰箱.png",
      "zh": "冰箱",
      "id": "Kulkas",
      "en": "refrigerator",
      "tai": "ping-siunn"
    },
    {
      "urlImage": "assets/resource/phrases/daily/冷.png",
      "zh": "冷",
      "id": "dingin",
      "en": "cold",
      "tai": "líng"
    },
    {
      "urlImage": "assets/resource/phrases/daily/冷氣機.png",
      "zh": "冷氣機",
      "id": "AC",
      "en": "air conditioner",
      "tai": "léng-khì-ki"
    },
    {
      "urlImage": "assets/resource/phrases/daily/刷牙.png",
      "zh": "刷牙",
      "id": "sikat gigi",
      "en": "brush one's teeth",
      "tai": "sé-tshuì"
    },
    {
      "urlImage": "assets/resource/phrases/daily/剩菜剩飯.png",
      "zh": "剩菜剩飯",
      "id": "Sisa sayur dan nasi",
      "en": "leftover",
      "tai": "tshài-bué sīn-pn̄g"
    },
    {
      "urlImage": "assets/resource/phrases/daily/吸塵器.png",
      "zh": "吸塵器",
      "id": "Mesin penyedot debu",
      "en": "vacuum cleaner",
      "tai": "khip-tîn-khì"
    },
    {
      "urlImage": "assets/resource/phrases/daily/地震.png",
      "zh": "地震",
      "id": "Gempa bumi",
      "en": "earthquake",
      "tai": "tē-tāng"
    },
    {
      "urlImage": "assets/resource/phrases/daily/垃圾袋.png",
      "zh": "垃圾袋",
      "id": "plastik sampah",
      "en": "garbage bag",
      "tai": "pùn-sò-tē"
    },
    {
      "urlImage": "assets/resource/phrases/daily/垃圾車.png",
      "zh": "垃圾車",
      "id": "Mobil Sampah",
      "en": "garbage truck",
      "tai": "pùn-sò-tshia"
    },
    {
      "urlImage": "assets/resource/phrases/daily/報警.png",
      "zh": "報警",
      "id": "Lapor Polisi",
      "en": "call police",
      "tai": "pò-kíng"
    },
    {
      "urlImage": "assets/resource/phrases/daily/塑膠瓶.png",
      "zh": "塑膠瓶",
      "id": "botol plastik",
      "en": "plastic bottle",
      "tai": "Sòo-ka-hôo"
    },
    {
      "urlImage": "assets/resource/phrases/daily/大衣.png",
      "zh": "大衣",
      "id": "Mantel",
      "en": "overcoat",
      "tai": "tuā-i"
    },
    {
      "urlImage": "assets/resource/phrases/daily/失火.png",
      "zh": "失火",
      "id": "Kebakaran",
      "en": "fire",
      "tai": "hué-sio"
    },
    {
      "urlImage": "assets/resource/phrases/daily/子母車.png",
      "zh": "子母車",
      "id": "Gerobak sampah",
      "en": "wheelie bin",
      "tai": "tsú-bió-tshia"
    },
    {
      "urlImage": "assets/resource/phrases/daily/安全帽.png",
      "zh": "安全帽",
      "id": "Helm",
      "en": "helmet",
      "tai": "thih-bō"
    },
    {
      "urlImage": "assets/resource/phrases/daily/客廳.png",
      "zh": "客廳",
      "id": "Ruang tamu",
      "en": "living room",
      "tai": "kheh-thiann"
    },
    {
      "urlImage": "assets/resource/phrases/daily/小白菜.png",
      "zh": "小白菜",
      "id": "Kubis Cina",
      "en": "Bok-choy",
      "tai": "sió-pe̍h-tshài"
    },
    {
      "urlImage": "assets/resource/phrases/daily/廢電線.png",
      "zh": "廢電線",
      "id": "Kabel Bekas",
      "en": "waste wire",
      "tai": "huì tiān-suànn"
    },
    {
      "urlImage": "assets/resource/phrases/daily/微波爐.png",
      "zh": "微波爐",
      "id": "Microwave",
      "en": "microwave oven",
      "tai": "bî-pho-lôo"
    },
    {
      "urlImage": "assets/resource/phrases/daily/悠遊卡.png",
      "zh": "悠遊卡",
      "id": "easycard",
      "en": "easycard",
      "tai": "Iû-iû-kha̍h"
    },
    {
      "urlImage": "assets/resource/phrases/daily/手套.png",
      "zh": "手套",
      "id": "saruang tangan",
      "en": "glove",
      "tai": "tshiú-lok-á"
    },
    {
      "urlImage": "assets/resource/phrases/daily/手錶.png",
      "zh": "手錶",
      "id": "jam tangan",
      "en": "watch",
      "tai": "tshiú-pió-á"
    },
    {
      "urlImage": "assets/resource/phrases/daily/拖把.png",
      "zh": "拖把",
      "id": "sapu pel",
      "en": "mop",
      "tai": "pòo-lu-á"
    },
    {
      "urlImage": "assets/resource/phrases/daily/拖鞋.png",
      "zh": "拖鞋",
      "id": "Sandal",
      "en": "sandals",
      "tai": "tshián-thua-á"
    },
    {
      "urlImage": "assets/resource/phrases/daily/捷運.png",
      "zh": "捷運",
      "id": "MRT",
      "en": "MRT",
      "tai": "tsia̍t-ūn"
    },
    {
      "urlImage": "assets/resource/phrases/daily/掃地機器人.png",
      "zh": "掃地機器人",
      "id": "Robot penyapu",
      "en": "robot vacuum",
      "tai": "sàu thôo-kha ki-khì-lâng"
    },
    {
      "urlImage": "assets/resource/phrases/daily/掃把.png",
      "zh": "掃把",
      "id": "Sapu",
      "en": "broom",
      "tai": "sàu-tshiú"
    },
    {
      "urlImage": "assets/resource/phrases/daily/掏耳朵.png",
      "zh": "掏耳朵",
      "id": "Membersihkan Telinga",
      "en": "clean ear",
      "tai": "jîm hīnn-á"
    },
    {
      "urlImage": "assets/resource/phrases/daily/散步.png",
      "zh": "散步",
      "id": "jalan jalan",
      "en": "take a walk",
      "tai": "sàn-pōo"
    },
    {
      "urlImage": "assets/resource/phrases/daily/果核.png",
      "zh": "果核",
      "id": "Biji buah",
      "en": "fruit stone",
      "tai": "kó-hu̍t"
    },
    {
      "urlImage": "assets/resource/phrases/daily/梳頭髮.png",
      "zh": "梳頭髮",
      "id": "Menyisir rambut",
      "en": "brush hair",
      "tai": "lua̍h thâu-mn̂g"
    },
    {
      "urlImage": "assets/resource/phrases/daily/毛巾.png",
      "zh": "毛巾",
      "id": "handuk",
      "en": "towel",
      "tai": "bīn-kin"
    },
    {
      "urlImage": "assets/resource/phrases/daily/氣爆.png",
      "zh": "氣爆",
      "id": "Ledakan gas",
      "en": "gas explosion",
      "tai": "khì-po̍k"
    },
    {
      "urlImage": "assets/resource/phrases/daily/水果皮.png",
      "zh": "水果皮",
      "id": "kulit buah",
      "en": "peel",
      "tai": "tsuí-kó-phî"
    },
    {
      "urlImage": "assets/resource/phrases/daily/水桶.png",
      "zh": "水桶",
      "id": "ember",
      "en": "bucket",
      "tai": "suān-tháng"
    },
    {
      "urlImage": "assets/resource/phrases/daily/洋蔥.png",
      "zh": "洋蔥",
      "id": "Bawang Bombay",
      "en": "onion",
      "tai": "iûnn-tshang"
    },
    {
      "urlImage": "assets/resource/phrases/daily/洗面乳.png",
      "zh": "洗面乳",
      "id": "Sabun pembersih muka",
      "en": "facial cleaning foam",
      "tai": "sé-bīn-tsō"
    },
    {
      "urlImage": "assets/resource/phrases/daily/洗髮精.png",
      "zh": "洗髮精",
      "id": "sampo",
      "en": "shampoo",
      "tai": "sé-huat-tsing"
    },
    {
      "urlImage": "assets/resource/phrases/daily/涼涼的.png",
      "zh": "涼涼的",
      "id": "Rasa sejuk",
      "en": "cool",
      "tai": "liâng-liâng ê"
    },
    {
      "urlImage": "assets/resource/phrases/daily/淹水.png",
      "zh": "淹水",
      "id": "Banjir",
      "en": "flooding",
      "tai": "im-tsuí"
    },
    {
      "urlImage": "assets/resource/phrases/daily/烘碗機.png",
      "zh": "烘碗機",
      "id": "Mesin Pengering Mangkuk",
      "en": "dish dryer",
      "tai": "hang-uánn-ki"
    },
    {
      "urlImage": "assets/resource/phrases/daily/烤箱.png",
      "zh": "烤箱",
      "id": "Pemanggang",
      "en": "oven",
      "tai": "tiān-hang-siunn"
    },
    {
      "urlImage": "assets/resource/phrases/daily/熱.png",
      "zh": "熱",
      "id": "panas",
      "en": "hot",
      "tai": "jua̍h"
    },
    {
      "urlImage": "assets/resource/phrases/daily/燈管.png",
      "zh": "燈管",
      "id": "Lampu neon",
      "en": "light tubes",
      "tai": "ting-hû"
    },
    {
      "urlImage": "assets/resource/phrases/daily/燕麥.png",
      "zh": "燕麥",
      "id": "Oatmeal",
      "en": "oats",
      "tai": "iàn-be̍h"
    },
    {
      "urlImage": "assets/resource/phrases/daily/牙刷.png",
      "zh": "牙刷",
      "id": "sikat gigi",
      "en": "toothbrush",
      "tai": "khí-bín-á"
    },
    {
      "urlImage": "assets/resource/phrases/daily/牙籤.png",
      "zh": "牙籤",
      "id": "Tusuk gigi",
      "en": "toothpick",
      "tai": "khí-thok-á"
    },
    {
      "urlImage": "assets/resource/phrases/daily/牙膏.png",
      "zh": "牙膏",
      "id": "pasta gigi",
      "en": "toothpaste",
      "tai": "khí-ko"
    },
    {
      "urlImage": "assets/resource/phrases/daily/牛肉.png",
      "zh": "牛肉",
      "id": "daging sapi",
      "en": "beef",
      "tai": "gû-bah"
    },
    {
      "urlImage": "assets/resource/phrases/daily/玻璃.png",
      "zh": "玻璃",
      "id": "kaca",
      "en": "glass",
      "tai": "po-lê"
    },
    {
      "urlImage": "assets/resource/phrases/daily/皮帶.png",
      "zh": "皮帶",
      "id": "Tali pinggang",
      "en": "belt",
      "tai": "phuê-tuà"
    },
    {
      "urlImage": "assets/resource/phrases/daily/短袖.png",
      "zh": "短袖",
      "id": "Lengan Pendek",
      "en": "short sleeve",
      "tai": "té-ńg"
    },
    {
      "urlImage": "assets/resource/phrases/daily/社區中心.png",
      "zh": "社區中心",
      "id": "Pusat komunitas",
      "en": "community center",
      "tai": "siā-khu tiong-sim"
    },
    {
      "urlImage": "assets/resource/phrases/daily/稀飯.png",
      "zh": "稀飯",
      "id": "Bubur",
      "en": "rice porridge",
      "tai": "ám-muê-á"
    },
    {
      "urlImage": "assets/resource/phrases/daily/空心菜.png",
      "zh": "空心菜",
      "id": "Kangkung",
      "en": "water spinach",
      "tai": "ìng-tshài"
    },
    {
      "urlImage": "assets/resource/phrases/daily/空氣清淨機.png",
      "zh": "空氣清淨機",
      "id": "Mesin pembersih udara",
      "en": "air purifier",
      "tai": "khong-khì tshing-tsēng-ki"
    },
    {
      "urlImage": "assets/resource/phrases/daily/米酒.png",
      "zh": "米酒",
      "id": "Arak beras",
      "en": "rice wine",
      "tai": "bí-tsiú"
    },
    {
      "urlImage": "assets/resource/phrases/daily/糖.png",
      "zh": "糖",
      "id": "Gula",
      "en": "sugar",
      "tai": "thn̂g"
    },
    {
      "urlImage": "assets/resource/phrases/daily/紙.png",
      "zh": "紙",
      "id": "kertas",
      "en": "paper",
      "tai": "tsuá"
    },
    {
      "urlImage": "assets/resource/phrases/daily/絲巾.png",
      "zh": "絲巾",
      "id": "Syal",
      "en": "scarf",
      "tai": "si-kin"
    },
    {
      "urlImage": "assets/resource/phrases/daily/繃帶.png",
      "zh": "繃帶",
      "id": "Perban",
      "en": "bandage",
      "tai": "io̍h-tsuí-pòo"
    },
    {
      "urlImage": "assets/resource/phrases/daily/肥皂.png",
      "zh": "肥皂",
      "id": "sabun",
      "en": "soap",
      "tai": "sap-bûn"
    },
    {
      "urlImage": "assets/resource/phrases/daily/臥室.png",
      "zh": "臥室",
      "id": "Kamar tidur",
      "en": "bedroom",
      "tai": "khùn-pâng"
    },
    {
      "urlImage": "assets/resource/phrases/daily/舊衣回收.png",
      "zh": "舊衣回收",
      "id": "Daur Ulang Pakaian Lama",
      "en": "old clothing recycle",
      "tai": "kū-sann huê-siu"
    },
    {
      "urlImage": "assets/resource/phrases/daily/落葉.png",
      "zh": "落葉",
      "id": "Daun Gugur",
      "en": "fallen leaves",
      "tai": "lak-hio̍h"
    },
    {
      "urlImage": "assets/resource/phrases/daily/葡萄.png",
      "zh": "葡萄",
      "id": "Anggur",
      "en": "grape",
      "tai": "phû-tô"
    },
    {
      "urlImage": "assets/resource/phrases/daily/衛生棉.png",
      "zh": "衛生棉",
      "id": "Pembalut",
      "en": "sanitary towel",
      "tai": "tsah-pòo"
    },
    {
      "urlImage": "assets/resource/phrases/daily/衛生紙.png",
      "zh": "衛生紙",
      "id": "tissue",
      "en": "toilet paper",
      "tai": "uē-sing-tsuá"
    },
    {
      "urlImage": "assets/resource/phrases/daily/褲子.png",
      "zh": "褲子",
      "id": "celana",
      "en": "pants",
      "tai": "khòo"
    },
    {
      "urlImage": "assets/resource/phrases/daily/襪子.png",
      "zh": "襪子",
      "id": "kaos kaki",
      "en": "socks",
      "tai": "bue̍h"
    },
    {
      "urlImage": "assets/resource/phrases/daily/襯衫.png",
      "zh": "襯衫",
      "id": "Kemeja",
      "en": "shirt",
      "tai": "sin-té-sann"
    },
    {
      "urlImage": "assets/resource/phrases/daily/西瓜.png",
      "zh": "西瓜",
      "id": "Semangka",
      "en": "watermelon",
      "tai": "si-kue"
    },
    {
      "urlImage": "assets/resource/phrases/daily/計程車.png",
      "zh": "計程車",
      "id": "taxi",
      "en": "taxi",
      "tai": "kheh-thîng-tshia"
    },
    {
      "urlImage": "assets/resource/phrases/daily/豆漿.png",
      "zh": "豆漿",
      "id": "Susu Kacang",
      "en": "soy milk",
      "tai": "tāu-ling"
    },
    {
      "urlImage": "assets/resource/phrases/daily/豬肉.png",
      "zh": "豬肉",
      "id": "danging babi",
      "en": "pork",
      "tai": "ti-bah"
    },
    {
      "urlImage": "assets/resource/phrases/daily/農會.png",
      "zh": "農會",
      "id": "Asosiasi pertanian",
      "en": "agricultural association",
      "tai": "lông-huē"
    },
    {
      "urlImage": "assets/resource/phrases/daily/郵局.png",
      "zh": "郵局",
      "id": "Kantor pos",
      "en": "Post Office",
      "tai": "iû-kio̍k"
    },
    {
      "urlImage": "assets/resource/phrases/daily/醬油.png",
      "zh": "醬油",
      "id": "Kecap",
      "en": "soy sauce",
      "tai": "tāu-iû"
    },
    {
      "urlImage": "assets/resource/phrases/daily/金針菇.png",
      "zh": "金針菇",
      "id": "Jamur enoki",
      "en": "enoki mushroom",
      "tai": "kim-tsiam-koo"
    },
    {
      "urlImage": "assets/resource/phrases/daily/鋁箔包.png",
      "zh": "鋁箔包",
      "id": "Tetra pak",
      "en": "tetra pak",
      "tai": "khin-gîn-po̍h pau"
    },
    {
      "urlImage": "assets/resource/phrases/daily/錢包.png",
      "zh": "錢包",
      "id": "Dompet",
      "en": "purse",
      "tai": "phuê-pau-á"
    },
    {
      "urlImage": "assets/resource/phrases/daily/鐵鋁.png",
      "zh": "鐵鋁",
      "id": "Aluminium",
      "en": "tin",
      "tai": "thih-khin-gîn"
    },
    {
      "urlImage": "assets/resource/phrases/daily/長袖.png",
      "zh": "長袖",
      "id": "Lengan Panjang",
      "en": "long sleeve",
      "tai": "tn̂g-ńg"
    },
    {
      "urlImage": "assets/resource/phrases/daily/除濕機.png",
      "zh": "除濕機",
      "id": "Mesin pengering udara",
      "en": "dehumidifier",
      "tai": "tû-sip-ki"
    },
    {
      "urlImage": "assets/resource/phrases/daily/陽台.png",
      "zh": "陽台",
      "id": "Balkon",
      "en": "balcony",
      "tai": "iông-tâi"
    },
    {
      "urlImage": "assets/resource/phrases/daily/雞肉.png",
      "zh": "雞肉",
      "id": "Daging ayam",
      "en": "chicken",
      "tai": "ke-bah"
    },
    {
      "urlImage": "assets/resource/phrases/daily/雨衣.png",
      "zh": "雨衣",
      "id": "Baju Hujan",
      "en": "raincoat",
      "tai": "hōo-sann"
    },
    {
      "urlImage": "assets/resource/phrases/daily/電池.png",
      "zh": "電池",
      "id": "Baterai",
      "en": "battery",
      "tai": "tiān-tî"
    },
    {
      "urlImage": "assets/resource/phrases/daily/面紙.png",
      "zh": "面紙",
      "id": "Tisu wajah",
      "en": "tissue paper",
      "tai": "bīn-tsuá"
    },
    {
      "urlImage": "assets/resource/phrases/daily/鞋子.png",
      "zh": "鞋子",
      "id": "sepatu",
      "en": "shoes",
      "tai": "ê-á"
    },
    {
      "urlImage": "assets/resource/phrases/daily/颱風.png",
      "zh": "颱風",
      "id": "Angin topan",
      "en": "typhoon",
      "tai": "hong-thai"
    },
    {
      "urlImage": "assets/resource/phrases/daily/飯.png",
      "zh": "飯",
      "id": "nasi",
      "en": "rice",
      "tai": "pn̄g"
    },
    {
      "urlImage": "assets/resource/phrases/daily/飯廳.png",
      "zh": "飯廳",
      "id": "Ruang makan",
      "en": "dining room",
      "tai": "tsia̍h-pn̄g-thiann"
    },
    {
      "urlImage": "assets/resource/phrases/daily/香菇.png",
      "zh": "香菇",
      "id": "Jamur",
      "en": "shiitake mushroom",
      "tai": "hiunn-koo"
    },
    {
      "urlImage": "assets/resource/phrases/daily/骨頭.png",
      "zh": "骨頭",
      "id": "tulang",
      "en": "bone",
      "tai": "kut-thâu"
    },
    {
      "urlImage": "assets/resource/phrases/daily/高鐵.png",
      "zh": "高鐵",
      "id": "High Speed Rail",
      "en": "Taiwan High Speed Rail",
      "tai": "ko-thih"
    },
    {
      "urlImage": "assets/resource/phrases/daily/魚.png",
      "zh": "魚",
      "id": "ikan",
      "en": "fish",
      "tai": "hî"
    },
    {
      "urlImage": "assets/resource/phrases/daily/鳳梨.png",
      "zh": "鳳梨",
      "id": "nanas",
      "en": "pineapple",
      "tai": "ông-lâi"
    },
    {
      "urlImage": "assets/resource/phrases/daily/鴨肉.png",
      "zh": "鴨肉",
      "id": "Daging Bebek",
      "en": "duck meat",
      "tai": "ah-bah"
    },
    {
      "urlImage": "assets/resource/phrases/daily/鹽巴.png",
      "zh": "鹽巴",
      "id": "Garam",
      "en": "salt",
      "tai": "iâm-hue-á"
    },
    {"urlImage": "assets/resource/phrases/daily/麵.png",
     "zh": "麵", 
     "id": "mie",
     "en": "noodle",
     "tai": "mī"
    },
    {
      "urlImage": "assets/resource/phrases/daily/麵包.png",
      "zh": "麵包",
      "id": "Roti",
      "en": "bread",
      "tai": "mī-pau"
    },
    {
      "urlImage": "assets/resource/phrases/daily/麻油.png",
      "zh": "麻油",
      "id": "Minyak wijen",
      "en": "sesame oil",
      "tai": "muâ-iû"
    },
  ];
}
