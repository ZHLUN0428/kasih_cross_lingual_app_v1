import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:kasih_cross_lingual_app/functions/swipable_wordcard.dart';
import '../../../../controls/control_page_and_auth.dart';
import 'package:card_swiper/card_swiper.dart';

import '../../../../translationPage/mi2sApis/socket_tts.dart';

class DailySentences extends StatefulWidget {
  const DailySentences({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;

  @override
  State<DailySentences> createState() => _DailySentencesState();
}

class _DailySentencesState extends State<DailySentences> {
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
      "urlImage": "assets/resource/sentences/daily/你明白了嗎.png",
      "zh": "你明白了嗎",
      "id": "Apakah anda mengerti",
      "en": "Do you understand",
      "tai": "lí kám bîng-pi̍k--ah"
    },
    {
      "urlImage": "assets/resource/sentences/daily/你穿好衣服了嗎.png",
      "zh": "你穿好衣服了嗎",
      "id": "Apakah anda sudah berpakaian",
      "en": "Have you finished dressing",
      "tai": "lí sann kám tshīng-hònn--ah"
    },
    {
      "urlImage": "assets/resource/sentences/daily/到公園走走好了.png",
      "zh": "到公園走走好了",
      "id": "Pergi jalan-jalan ke taman saja",
      "en": "Let's go to the park for a stroll",
      "tai": "kàu kong-hn̂g lau tann-hó-à"
    },
    {
      "urlImage": "assets/resource/sentences/daily/去上洗手間.png",
      "zh": "去上洗手間",
      "id": "Pergi ke kamar mandi",
      "en": "To the toilet",
      "tai": "khì tsiūnn sé-tshíu-king"
    },
    {
      "urlImage": "assets/resource/sentences/daily/去哪裡了.png",
      "zh": "去哪裡了",
      "id": "Pergi kemanakah",
      "en": "Where did you go",
      "tai": "khì tó-uī--ah"
    },
    {
      "urlImage": "assets/resource/sentences/daily/可以幫忙一下嗎.png",
      "zh": "可以幫忙一下嗎",
      "id": "Apakah boleh bantu sebentar",
      "en": "Could you help me",
      "tai": "ē-sái kám pang-bâng tsi̍t-ē"
    },
    {
      "urlImage": "assets/resource/sentences/daily/可以幫忙倒杯水嗎.png",
      "zh": "可以幫忙倒杯水嗎",
      "id": "Apakah bolen bantu menuang segelas air",
      "en": "Could you get me a glass of water",
      "tai": "ē-sái kám pang-bâng tó pue tsuí"
    },
    {
      "urlImage": "assets/resource/sentences/daily/好的我先查地址.png",
      "zh": "好的我先查地址",
      "id": "Baik, saya periksa alamat terlebih dahulu",
      "en": "OK, I'll first check the address",
      "tai": "hó ê guá sing tshâ tē-tsí"
    },
    {
      "urlImage": "assets/resource/sentences/daily/對這些都是我的.png",
      "zh": "對這些都是我的",
      "id": "Betul, ini adalah milik saya",
      "en": "Yes, these are mine",
      "tai": "tuì tsia--ê lóng sī guá ê"
    },
    {
      "urlImage": "assets/resource/sentences/daily/就在附近.png",
      "zh": "就在附近",
      "id": "Ada di sekitar sini",
      "en": "It's close by",
      "tai": "tio̍h tī hù-kīn"
    },
    {
      "urlImage": "assets/resource/sentences/daily/已經吃過了.png",
      "zh": "已經吃過了",
      "id": "Sudah minum",
      "en": "Already taken",
      "tai": "í-king tsia̍h siunn--ah"
    },
    {
      "urlImage": "assets/resource/sentences/daily/忘記帶錢了嗎.png",
      "zh": "忘記帶錢了嗎",
      "id": "Apakah lupa membawa uang",
      "en": "Have you forgotten your money",
      "tai": "bē-kì-tit kám tshuà tsînn--ah"
    },
    {
      "urlImage": "assets/resource/sentences/daily/想出去散步嗎.png",
      "zh": "想出去散步嗎",
      "id": "Apakah ingin pergi keluar jalan-jalan",
      "en": "Do you want to go out for a walk",
      "tai": "siūnn kám tshut-khì sàn-pōo"
    },
    {
      "urlImage": "assets/resource/sentences/daily/想喝熱茶.png",
      "zh": "想喝熱茶",
      "id": "Ingin minum air teh panas",
      "en": "I want to drink hot tea",
      "tai": "siūnn lim jua̍h tê"
    },
    {
      "urlImage": "assets/resource/sentences/daily/我們回家拿.png",
      "zh": "我們回家拿",
      "id": "Kita pulang ke rumah untuk mengambil",
      "en": "Let's go back home to get it",
      "tai": "lán tńg--khì the̍h"
    },
    {
      "urlImage": "assets/resource/sentences/daily/我們往後坐一點.png",
      "zh": "我們往後坐一點",
      "id": "Kita duduk ke arah belakang sedikit",
      "en": "Let's sit further back",
      "tai": "lán ji̍t-āu tsē tsi̍t-tiám"
    },
    {
      "urlImage": "assets/resource/sentences/daily/我先去放水.png",
      "zh": "我先去放水",
      "id": "Saya mengisi air di bak mandi dulu",
      "en": "I'll go and turn the shower on",
      "tai": "guá sing khì khǹg tsuí"
    },
    {
      "urlImage": "assets/resource/sentences/daily/我再調整一下.png",
      "zh": "我再調整一下",
      "id": "Saya menyesuaikan lagi",
      "en": "I'll adjust it a bit",
      "tai": "guá koh tiâu-tsíng tsi̍t-ē"
    },
    {
      "urlImage": "assets/resource/sentences/daily/我去倒溫水.png",
      "zh": "我去倒溫水",
      "id": "Saya pergi menuang air hangat",
      "en": "I'll go and pour a glass of warm water",
      "tai": "guá khì tó un-tsuí"
    },
    {
      "urlImage": "assets/resource/sentences/daily/我明白了.png",
      "zh": "我明白了",
      "id": "Saya sudah mengerti",
      "en": "I understand",
      "tai": "guá bîng-pi̍k--ah"
    },
    {
      "urlImage": "assets/resource/sentences/daily/挑選軟一點的食物.png",
      "zh": "挑選軟一點的食物",
      "id": "Pilih makanan yang agak lunak",
      "en": "Pick some softer food",
      "tai": "thiau-suán nńg tsi̍t-tiám ê mi̍h-tsia̍h"
    },
    {
      "urlImage": "assets/resource/sentences/daily/昨天睡得不好.png",
      "zh": "昨天睡得不好",
      "id": "Kemarin tidur tidak nyenyak",
      "en": "I didn't sleep well yesterday",
      "tai": "tsa-hng khùn kah m̄ hó"
    },
    {
      "urlImage": "assets/resource/sentences/daily/是想睡覺嗎.png",
      "zh": "是想睡覺嗎",
      "id": "Apakah ingin tidur",
      "en": "Do you want to sleep",
      "tai": "kám sī siūnn khùn"
    },
    {
      "urlImage": "assets/resource/sentences/daily/有人在按門鈴.png",
      "zh": "有人在按門鈴",
      "id": "Ada orang yang memencet bel pintu",
      "en": "Someone's ringing the bell",
      "tai": "ū lâng tī tshi̍h tiān-lîng"
    },
    {
      "urlImage": "assets/resource/sentences/daily/有點忙等我一下.png",
      "zh": "有點忙等我一下",
      "id": "Sedikit sibuk, tunggu saya sebentar",
      "en": "I'm a bit busy, wait for me",
      "tai": "ū-tām-po̍h bâng tán guá tsi̍t-ē"
    },
    {
      "urlImage": "assets/resource/sentences/daily/水溫太燙了.png",
      "zh": "水溫太燙了",
      "id": "Suhu air terlalu panas",
      "en": "The water is too hot",
      "tai": "tsuí-un siunn thǹg--ah"
    },
    {
      "urlImage": "assets/resource/sentences/daily/沒問題.png",
      "zh": "沒問題",
      "id": "Tidak masalah",
      "en": "No problem",
      "tai": "bô būn-tê"
    },
    {
      "urlImage": "assets/resource/sentences/daily/溫水還是冷水.png",
      "zh": "溫水還是冷水",
      "id": "Air hangat atau air dingin",
      "en": "Warm or cold water",
      "tai": "un-tsuí ia̍h-sī líng-tsuí"
    },
    {
      "urlImage": "assets/resource/sentences/daily/現在想洗澡了.png",
      "zh": "現在想洗澡了",
      "id": "Sekarang ingin mandi",
      "en": "Want to take a shower now",
      "tai": "tsit-má siūnn sé-sin-khu--ah"
    },
    {
      "urlImage": "assets/resource/sentences/daily/現在有空嗎.png",
      "zh": "現在有空嗎",
      "id": "Apakah sekarang sudah sempat",
      "en": "Are you free now",
      "tai": "tsit-má kám ū-îng"
    },
    {
      "urlImage": "assets/resource/sentences/daily/甚麼聲音.png",
      "zh": "甚麼聲音",
      "id": "Suara apakah",
      "en": "What's that sound",
      "tai": "甚麼聲音"
    },
    {
      "urlImage": "assets/resource/sentences/daily/累了嗎.png",
      "zh": "累了嗎",
      "id": "Apakah sudah lelah",
      "en": "Are you tired",
      "tai": "luí kám--ah"
    },
    {
      "urlImage": "assets/resource/sentences/daily/要喝溫水嗎.png",
      "zh": "要喝溫水嗎",
      "id": "Apakah ingin minum air hangat",
      "en": "Do you want to drink warm water",
      "tai": "beh kám lim un-tsuí"
    },
    {
      "urlImage": "assets/resource/sentences/daily/讓我想想.png",
      "zh": "讓我想想",
      "id": "Saya pikir-pikir dulu",
      "en": "Let me think",
      "tai": "hōo guá su-su"
    },
    {
      "urlImage": "assets/resource/sentences/daily/距離很遠嗎.png",
      "zh": "距離很遠嗎",
      "id": "Apakah jaraknya sangat jauh",
      "en": "Is it far away",
      "tai": "kī-lī kám tsiânn hn̄g"
    },
    {
      "urlImage": "assets/resource/sentences/daily/這些是你的嗎.png",
      "zh": "這些是你的嗎",
      "id": "Apakah ini adalah milik anda",
      "en": "Are these yours",
      "tai": "tsia--ê kám sī lí ê"
    },
    {
      "urlImage": "assets/resource/sentences/daily/這是對的還是錯的.png",
      "zh": "這是對的還是錯的",
      "id": "Apakah ini yang benar atau yang salah",
      "en": "Is this right or wrong",
      "tai": "tse sī tuì ê koh--sī tshò ê"
    },
    {
      "urlImage": "assets/resource/sentences/daily/這樣夠了.png",
      "zh": "這樣夠了",
      "id": "Ini sudah cukup",
      "en": "This is enough",
      "tai": "án-ne-senn kàu--ah"
    },
    {
      "urlImage": "assets/resource/sentences/daily/還沒快好了.png",
      "zh": "還沒,快好了",
      "id": "Belum, hampir selesai",
      "en": "Not yet, soon",
      "tai": "koh bô , kín hó--ah"
    },
    {
      "urlImage": "assets/resource/sentences/daily/還要再加一點水嗎.png",
      "zh": "還要再加一點水嗎",
      "id": "Apakah masih mau menambah air",
      "en": "Do you want more water",
      "tai": "koh kám beh koh ka tsi̍t-tiám tsuí"
    },
    {
      "urlImage": "assets/resource/sentences/daily/靠電視太近了.png",
      "zh": "靠電視太近了",
      "id": "Terlalu dekat dengan televisi",
      "en": "Too close to the TV",
      "tai": "khò tiān-sī siunn kīn--ah"
    },
  ];
}
