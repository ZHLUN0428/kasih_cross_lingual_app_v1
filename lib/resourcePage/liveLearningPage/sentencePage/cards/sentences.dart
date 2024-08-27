import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/functions/swipable_wordcard.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:audioplayers/audioplayers.dart';

// import 'card_function.dart';
import 'card_function.dart';
import '../../../../controls/control_page_and_auth.dart';

class Sentences extends StatefulWidget {
  const Sentences({super.key, required this.currentPage, required this.category});
  final String category;
  final IndexControl currentPage;

  @override
  State<Sentences> createState() => _DailySentencesState();
}

class _DailySentencesState extends State<Sentences> {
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

    if (cards.isEmpty){
      return Container();
    }
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Swiper(
            controller: swiperController,
            onIndexChanged: (index) {
              setState(() {
                currentIndex = index;
              });
            },
            itemWidth: contextWidth * 0.85,
            itemHeight: contextHeight * 0.30,
            itemBuilder: (BuildContext context, int index) {
              return WordCard(urlImage: cards[index]['urlImage']!);
            },
            itemCount: cards.length,
            layout: SwiperLayout.STACK,
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.01,
          ),
          _buildLanguageTile(context, "zh", Icons.volume_up, Colors.red),
          _buildLanguageTile(context, "id", Icons.volume_up, Colors.blue),
          _buildLanguageTile(context, "en", Icons.volume_up, Colors.green),
          _buildLanguageTile(context, "tai", Icons.volume_up, Colors.orange),
          _buildLanguageTile(context, "hakka", Icons.volume_up, Colors.purple),
        ],
      ),
    );
  }

  Widget _buildLanguageTile(BuildContext context, String language, IconData icon, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Container(
        width: double.infinity,
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 16.0),
          trailing: IconButton(
            onPressed: () async {
              playLanguageVoice(language, currentIndex);
            },
            icon: Icon(
              icon,
              color: iconColor,
              size: 36,
            ),
          ),
          title: Text(
            cards[currentIndex][language]!,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
          tileColor: Colors.grey[200],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Future<void> playLanguageVoice(String language, int index) async {
    final audioPlayer = AudioPlayer();
    String path = cards[index]["${language}_voice"].toString().replaceAll("assets/", "");
    audioPlayer.play(AssetSource(path));
  }
}
