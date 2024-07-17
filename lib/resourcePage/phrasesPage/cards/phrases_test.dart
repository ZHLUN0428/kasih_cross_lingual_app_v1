import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/functions/swipable_wordcard.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:audioplayers/audioplayers.dart';

import 'card_function.dart';
import '../../../../controls/control_page_and_auth.dart';

class Phrases_test extends StatefulWidget {
  const Phrases_test({super.key, required this.currentPage, required this.category});
  final String category;
  final IndexControl currentPage;

  @override
  State<Phrases_test> createState() => _DailyPhrasesState();
}

class _DailyPhrasesState extends State<Phrases_test> {
  late List<Map<String, String>> cards;
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    cards = buildCard().where((card) => card['category'] == widget.category).toList();
    print("cards length:${cards.length}");
  }

  SwiperController swiperController = SwiperController();

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Swiper(
          controller: swiperController,
          onIndexChanged: (index) {
            setState(() {
              currentIndex = index;
            });
          },
          itemWidth: contextWidth * 0.80,
          itemHeight: contextHeight * 0.22,
          itemBuilder: (BuildContext context, int index) {
            return WordCard(urlImage: cards[index]['urlImage']!);
          },
          itemCount: cards.length,
          layout: SwiperLayout.STACK,
        ),
        SizedBox(
          height: MediaQuery.of(context).size.height*0.1,
        ),
        Padding(
          padding: const EdgeInsets.only(left: 0.0,right: 8.0),
          child: Row(
            children: [
              Expanded(
                child: IconButton(
                  onPressed: () async {
                    playLanguageVoice("zh", currentIndex);
                  },
                  icon: const Icon(
                    Icons.volume_up,
                    color: Colors.red,
                    size: 36,
                  ),
                ),
              ),
              Expanded(
                  child: Text(cards[currentIndex]['zh']!)
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 0.0,right: 8.0),
          child: Row(
            children: [
              Expanded(
                child: IconButton(
                  onPressed: () async {
                    playLanguageVoice("id", currentIndex);
                  },
                  icon: const Icon(
                    Icons.volume_up,
                    color: Colors.red,
                    size: 36,
                  ),
                ),
              ),
              Expanded(
                  child: Text(cards[currentIndex]['id']!)
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 0.0,right: 8.0),
          child: Row(
            children: [
              Expanded(
                child: IconButton(
                  onPressed: () async {
                    playLanguageVoice("en", currentIndex);
                  },
                  icon: const Icon(
                    Icons.volume_up,
                    color: Colors.red,
                    size: 36,
                  ),
                ),
              ),
              Expanded(
                  child: Text(cards[currentIndex]['en']!)
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 0.0,right: 8.0),
          child: Row(
            children: [
              Expanded(
                child: IconButton(
                  onPressed: () async {
                    playLanguageVoice("tai", currentIndex);
                  },
                  icon: const Icon(
                    Icons.volume_up,
                    color: Colors.red,
                    size: 36,
                  ),
                ),
              ),
              Expanded(
                  child: Text(cards[currentIndex]['tai']!)
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 0.0,right: 8.0),
          child: Row(
            children: [
              Expanded(
                child: IconButton(
                  onPressed: () async {
                    playLanguageVoice("hakka", currentIndex);
                  },
                  icon: const Icon(
                    Icons.volume_up,
                    color: Colors.red,
                    size: 36,
                  ),
                ),
              ),
              Expanded(
                  child: Text(cards[currentIndex]['hakka']!)
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> playLanguageVoice(String language, int index) async {
    final audioPlayer = AudioPlayer();
    String path = cards[index]["${language}_voice"].toString().replaceAll("assets/", "");
    audioPlayer.play(AssetSource(path));
  }
}
