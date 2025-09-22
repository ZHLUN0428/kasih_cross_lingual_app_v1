import 'dart:io';
import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/features/resources/presentation/card_tutorial.dart';
import 'package:kasih_cross_lingual_app/features/resources/presentation/widgets/play_language_voice.dart';
import 'package:kasih_cross_lingual_app/features/resources/presentation/widgets/taiyu_border.dart';
import 'package:kasih_cross_lingual_app/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/in_card_state.dart';

class CardsLayout extends StatefulWidget {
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
  _CardsLayoutState createState() => _CardsLayoutState();
}

class _CardsLayoutState extends State<CardsLayout> {
  static const int infinitePagesCount = 10000;
  late PageController _pageController;
  bool isTaiExpanded = false;
  bool isHakkaExpanded = false;
  List<String> languageOrder = ['zh', 'id', 'en', 'tai', 'hakka'];
  // List to maintain the order of languages
  SharedPreferences? _prefs;
  static const String _firstTimeKey = 'first_time_open_card';
  @override
  void initState() {
    super.initState();
    _initializePreferences();
    _pageController = PageController(initialPage: infinitePagesCount ~/ 2);
    _loadLanguageOrder();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<inCardState>(context, listen: false).setInCardsLayout(true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Provider.of<inCardState>(context).setInCardsLayout(true);
  }

  @override
  void dispose() {
    Provider.of<inCardState>(context, listen: false).setInCardsLayout(false);
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _initializePreferences() async {
    _prefs = await SharedPreferences.getInstance();
    bool? hasOpenedBefore = _prefs!.getBool(_firstTimeKey);
    if (hasOpenedBefore == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const TutorialPage(),
          ),
        );
      });
      await _prefs!.setBool(_firstTimeKey, true);
    }
  }

  Future<void> _loadLanguageOrder() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? savedOrder = prefs.getStringList('languageOrder');
    if (savedOrder != null && savedOrder.length == languageOrder.length) {
      setState(() {
        languageOrder = savedOrder;
      });
    }
  }

  // Save the current language order to SharedPreferences
  Future<void> _saveLanguageOrder() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('languageOrder', languageOrder);
  }

  @override
  Widget build(BuildContext context) {
    final double betweenSpacingHeight = widget.imageHeight * 0.125;

    return PageView.builder(
      controller: _pageController,
      itemBuilder: (context, index) {
        final realIndex = index % widget.cards.length;

        return SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Image Section
              ClipRRect(
                borderRadius: BorderRadius.circular(10.0),
                child: SizedBox(
                  width: widget.contextWidth * 0.85,
                  height: widget.imageHeight,
                  child: Image.file(
                    File(widget.cards[realIndex]['urlImage']!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: betweenSpacingHeight),
              // Language Tiles Section
              _buildReorderableLanguageTiles(context, realIndex),
            ],
          ),
        );
      },
      itemCount: infinitePagesCount,
      onPageChanged: (index) {
        final realIndex = index % widget.cards.length;
        widget.onIndexChanged(realIndex);
      },
    );
  }

  Widget _buildReorderableLanguageTiles(BuildContext context, int index) {
    return ReorderableListView(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      onReorder: (oldIndex, newIndex) async {
        setState(() {
          if (newIndex > oldIndex) {
            newIndex -= 1;
          }
          final String language = languageOrder.removeAt(oldIndex);
          languageOrder.insert(newIndex, language);
        });
        await _saveLanguageOrder();
      },
      children: languageOrder.map((language) {
        if (language == 'tai') {
          return _buildSpecialLanguageTile(
              key: ValueKey('tai_$index'),
              context: context,
              tileHeight: widget.tileHeight,
              index: index,
              onToggle: () => setState(() => isTaiExpanded = !isTaiExpanded),
              language: "tai",
              transcription: "tailo",
              micColor: Colors.orange);
        } else if (language == 'hakka') {
          return _buildSpecialLanguageTile(
              key: ValueKey('hakka_$index'),
              context: context,
              tileHeight: widget.tileHeight,
              index: index,
              onToggle: () =>
                  setState(() => isHakkaExpanded = !isHakkaExpanded),
              language: "hakka",
              transcription: "hakka_pinyin",
              micColor: Colors.purple);
        } else {
          IconData icon;
          Color iconColor;
          switch (language) {
            case 'zh':
              icon = Icons.volume_up;
              iconColor = Colors.red;
              break;
            case 'id':
              icon = Icons.volume_up;
              iconColor = Colors.blue;
              break;
            case 'en':
              icon = Icons.volume_up;
              iconColor = Colors.green;
              break;
            default:
              icon = Icons.volume_up;
              iconColor = Colors.grey;
          }
          return _buildLanguageTile(
            key: ValueKey('${language}_$index'),
            context: context,
            language: language,
            icon: icon,
            iconColor: iconColor,
            tileHeight: widget.tileHeight,
            index: index,
          );
        }
      }).toList(),
    );
  }

  Widget _buildLanguageTile({
    required Key key,
    required BuildContext context,
    required String language,
    required IconData icon,
    required Color iconColor,
    required double tileHeight,
    required int index,
  }) {
    final fullSentence = widget.cards[index][language]!;

    return Padding(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            key: key,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Language Text
              Expanded(
                child: Text(
                  fullSentence,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              // Play Voice Icon
              IconButton(
                onPressed: () async {
                  await widget.audioPlayerService
                      .playLanguageVoice(language, index, widget.cards);
                },
                icon: Icon(
                  icon,
                  color: iconColor,
                  size: 36,
                ),
              ),
              // Drag Handle
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialLanguageTile(
      {required Key key,
      required BuildContext context,
      required double tileHeight,
      required int index,
      required VoidCallback onToggle,
      required String language,
      required String transcription,
      required Color micColor}) {
    final fullSentence = widget.cards[index][language]!;
    final tailoTranslation = widget.cards[index][transcription];
    return Padding(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: AnimatedBorder(
        isPulsating: !(language == "tai"
            ? isTaiExpanded
            : isHakkaExpanded), // Pulsate when not expanded
        child: GestureDetector(
          onTap: () {
            onToggle();
          },
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          fullSentence,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          await widget.audioPlayerService
                              .playLanguageVoice(language, index, widget.cards);
                        },
                        icon: Icon(
                          Icons.volume_up,
                          color: micColor,
                          size: 36,
                        ),
                      ),
                    ],
                  ),
                  AnimatedSwitcher(
                    duration:
                        const Duration(milliseconds: 200), // Suitable duration
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SizeTransition(
                          sizeFactor: animation,
                          axisAlignment: -1.0,
                          child: child,
                        ),
                      );
                    },
                    child: (language == "tai" ? isTaiExpanded : isHakkaExpanded)
                        ? Padding(
                            key: const ValueKey('expanded'), // Unique key
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              tailoTranslation ?? "",
                              style: const TextStyle(
                                  fontSize: 14, color: Colors.black87),
                            ),
                          )
                        : const SizedBox(
                            key: ValueKey('collapsed'),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
