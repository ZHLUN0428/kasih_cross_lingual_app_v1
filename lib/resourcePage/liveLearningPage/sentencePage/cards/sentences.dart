import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/functions/card_dialog.dart';
import 'package:kasih_cross_lingual_app/functions/play_language_voice.dart';
import 'package:card_swiper/card_swiper.dart';
import 'card_function.dart';
import '../../../../controls/control_page_and_auth.dart';

class Sentences extends StatefulWidget {
  const Sentences({super.key, required this.currentPage, required this.category, required this.audioPlayerService});
  final String category;
  final IndexControl currentPage;
  final AudioPlayerService audioPlayerService;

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
    widget.audioPlayerService.stop(); // Stop audio when disposing
    super.dispose();
  }

  SwiperController swiperController = SwiperController();

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;

    final double appbarHeight = contextHeight * 0.08; 
    final double navbarHeight = contextHeight * 0.1; 
    final double availableHeight = contextHeight - appbarHeight - navbarHeight;

    final double topSpacingHeight = availableHeight * 0.000;  
    final double imageHeight = availableHeight * 0.35;       
    final double betweenSpacingHeight = availableHeight * 0.02; 
    final double tileHeight = availableHeight * 0.08;        

    if (cards.isEmpty) {
      return Container();
    }
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(height: topSpacingHeight), // Top spacing

          // Image Swiper
          Swiper(
            controller: swiperController,
            onIndexChanged: (index) {
              setState(() {
                currentIndex = index;
              });
            },
            itemWidth: contextWidth * 0.85,
            itemHeight: imageHeight,
            itemBuilder: (BuildContext context, int index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(10.0), // Rounded corners for the image
                child: SizedBox(
                  width: contextWidth * 0.85,
                  height: imageHeight,
                  child: Image.asset(
                    cards[index]['urlImage']!,
                    fit: BoxFit.cover, // Ensures the image fills the container while preserving aspect ratio
                  ),
                ),
              );
            },
            itemCount: cards.length,
            layout: SwiperLayout.STACK,
          ),
          SizedBox(height: betweenSpacingHeight), // Spacing below the image

          // Language Tiles
          _buildLanguageTile(context, "zh", Icons.volume_up, Colors.red, tileHeight),
          _buildLanguageTile(context, "id", Icons.volume_up, Colors.blue, tileHeight),
          _buildLanguageTile(context, "en", Icons.volume_up, Colors.green, tileHeight),
          _buildLanguageTile(context, "tai", Icons.volume_up, Colors.orange, tileHeight),
          _buildLanguageTile(context, "hakka", Icons.volume_up, Colors.purple, tileHeight),
        ],
      ),
    );
  }

  // Updated _buildLanguageTile to accept tileHeight
  Widget _buildLanguageTile(BuildContext context, String language, IconData icon, Color iconColor, double tileHeight) {
    final fullSentence = cards[currentIndex][language] ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Container(
        width: double.infinity,
        height: tileHeight, // Set the height of each tile
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0), // Adjust padding as needed
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    final isOverflow = _isTextOverflowing(
                        BoxConstraints(maxWidth: tileHeight - 16.0), fullSentence);
                    if (isOverflow || language == 'tai') {
                      final translation = _getTranslation(language, fullSentence);
                      showDialog(
                        context: context,
                        builder: (context) => CardDialog(
                          text: fullSentence,
                          language: language,
                          translation: translation,
                          audioPlayerService: widget.audioPlayerService,
                          cards: cards,
                          index: currentIndex,
                        ),
                      );
                    }
                  },
                  child: Text(
                    fullSentence,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'SourceHanSans'),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              IconButton(
                onPressed: () async {
                  await widget.audioPlayerService.playLanguageVoice(language, currentIndex, cards);
                },
                icon: Icon(
                  icon,
                  color: iconColor,
                  size: 36,
                ),
              ),
            ],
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
    )..layout(maxWidth: constraints.maxWidth - constraints.maxWidth * 0.18);

    return textPainter.didExceedMaxLines;
  }

  String? _getTranslation(String language, String fullSentence) {
    if (language == 'tai') {
      return cards[currentIndex]['tailo'];
    } else if (language == 'zh') {
      return cards[currentIndex]['pinyin'];
    }
    return null;
  }
}
