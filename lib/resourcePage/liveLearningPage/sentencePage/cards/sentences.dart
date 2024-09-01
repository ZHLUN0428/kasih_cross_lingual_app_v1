import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/functions/card_dialog.dart';
import 'package:kasih_cross_lingual_app/functions/swipable_wordcard.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:audioplayers/audioplayers.dart';

// import 'card_function.dart';
import 'card_function.dart';
import '../../../../controls/control_page_and_auth.dart';

class Sentences extends StatefulWidget {
  const Sentences({super.key, required this.currentPage, required this.category,required this.audioPlayer});
  final String category;
  final IndexControl currentPage;
  final AudioPlayer audioPlayer;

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

  @override
  void dispose() {
    // Stop any audio playing when the widget is disposed
    widget.audioPlayer.stop();
    super.dispose();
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
  final fullSentence = cards[currentIndex][language]!;

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
    child: Container(
      width: double.infinity,
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.0),
        trailing: IconButton(
          onPressed: () async {
            playLanguageVoice(language, currentIndex,widget.audioPlayer);
          },
          icon: Icon(
            icon,
            color: iconColor,
            size: 36,
          ),
        ),
        title: LayoutBuilder(
          builder: (context, constraints) {
            final isOverflow = _isTextOverflowing(constraints, fullSentence);

            return GestureDetector(
              onTap: isOverflow || language == 'tai'
                  ? () {
                      final translation = _getTranslation(language, fullSentence);
                      showDialog(
                        context: context,
                        builder: (context) => CardDialog(
                          text: fullSentence,
                          language: language,
                          translation: translation,
                        ),
                      );
                    }
                  : null,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      fullSentence,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold,fontFamily: 'SourceHanSans'),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isOverflow || language == 'tai')
                    Icon(Icons.arrow_forward_ios, size: 16),
                ],
              ),
            );
          },
        ),
        tileColor: Colors.grey[200],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    ),
  );
}

bool _isTextOverflowing(BoxConstraints constraints, String text) {
  final textPainter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    ),
    maxLines: 1,
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: constraints.maxWidth-constraints.maxWidth*0.18);

  return textPainter.didExceedMaxLines;
}

String? _getTranslation(String language, String fullSentence) {
  // Adjust this mapping based on your actual logic for translations
  if (language == 'tai') {
    return cards[currentIndex]['tailo']; // Assuming 'translation' key contains the translation
  }else if(language == 'zh'){
    return cards[currentIndex]['pinyin'];
  }
  return null;
}

  Future<void> playLanguageVoice(String language, int index,AudioPlayer audioPlayer) async {
    await audioPlayer.stop();
    String path = cards[index]["${language}_voice"].toString().replaceAll("assets/", "");
    audioPlayer.play(AssetSource(path));
  }
}
