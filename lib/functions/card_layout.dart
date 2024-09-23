import 'dart:io';
import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/functions/card_dialog.dart';
import 'package:kasih_cross_lingual_app/functions/play_language_voice.dart';

class CardsLayout extends StatelessWidget {
  final List<Map<String, String>> cards;
  final int currentIndex;
  final Function(int) onIndexChanged;
  final SwiperController swiperController;
  final double contextWidth;
  final double imageHeight;
  final double tileHeight;
  final AudioPlayerService audioPlayerService;

  const CardsLayout({
    Key? key,
    required this.cards,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.swiperController,
    required this.contextWidth,
    required this.imageHeight,
    required this.tileHeight,
    required this.audioPlayerService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double betweenSpacingHeight = imageHeight * 0.125;

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Swiper(
          controller: swiperController,
          onIndexChanged: onIndexChanged,
          itemWidth: contextWidth * 0.88,
          itemHeight: imageHeight,
          itemBuilder: (BuildContext context, int index) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(10.0),
              child: SizedBox(
                width: contextWidth * 0.85,
                height: imageHeight,
                child: Image.file(
                  File(cards[index]['urlImage']!),
                  fit: BoxFit.cover,
                ),
              ),
            );
          },
          itemCount: cards.length,
          layout: SwiperLayout.STACK,
        ),
        SizedBox(height: betweenSpacingHeight),
        _buildLanguageTile(
            context, "zh", Icons.volume_up, Colors.red, tileHeight),
        _buildLanguageTile(
            context, "id", Icons.volume_up, Colors.blue, tileHeight),
        _buildLanguageTile(
            context, "en", Icons.volume_up, Colors.green, tileHeight),
        _buildLanguageTile(
            context, "tai", Icons.volume_up, Colors.orange, tileHeight),
        _buildLanguageTile(
            context, "hakka", Icons.volume_up, Colors.purple, tileHeight),
      ],
    );
  }

  Widget _buildLanguageTile(
    BuildContext context,
    String language,
    IconData icon,
    Color iconColor,
    double tileHeight,
  ) {
    final fullSentence = cards[currentIndex][language]!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Container(
        width: double.infinity,
        height: tileHeight,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isOverflow = _isTextOverflowing(constraints, fullSentence);

              return GestureDetector(
                onTap: isOverflow || language == 'tai'
                    ? () {
                        final translation =
                            _getTranslation(language, fullSentence);
                        showDialog(
                          context: context,
                          builder: (context) => CardDialog(
                            text: fullSentence,
                            language: language,
                            translation: translation,
                            audioPlayerService: audioPlayerService,
                            cards: cards,
                            index: currentIndex,
                          ),
                        );
                      }
                    : null,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        fullSentence,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isOverflow || language == 'tai')
                      const Icon(Icons.arrow_forward_ios, size: 16),

                    // Speaker button
                    IconButton(
                      onPressed: () async {
                        await audioPlayerService.playLanguageVoice(
                            language, currentIndex, cards);
                      },
                      icon: Icon(
                        icon, // Typically Icons.volume_up
                        color: iconColor,
                        size: 36,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  bool _isTextOverflowing(BoxConstraints constraints, String text) {
    final textPainter = TextPainter(
      text: TextSpan(
          text: text,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: constraints.maxWidth - constraints.maxWidth * 0.2);

    return textPainter.didExceedMaxLines;
  }

  String? _getTranslation(String language, String fullSentence) {
    // Adjust this mapping based on your actual logic for translations
    if (language == 'tai') {
      return cards[currentIndex]['tailo'];
    } else if (language == 'zh') {
      return cards[currentIndex]['pinyin'];
    }
    return null;
  }
}
