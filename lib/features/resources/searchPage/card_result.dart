import 'dart:io';
import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/download_page.dart';
import 'package:kasih_cross_lingual_app/functions/card_layout.dart';
import 'package:kasih_cross_lingual_app/functions/card_tutorial.dart';
import 'package:kasih_cross_lingual_app/functions/play_language_voice.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/card_function.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/sentencePage/cards/card_function.dart';
import 'package:kasih_cross_lingual_app/update_assets_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';

class SearchResultsPage extends StatefulWidget {
  final List<String> name;
  final AudioPlayerService audioPlayerService;
  final bool isPhrases;

  const SearchResultsPage({
    Key? key,
    required this.name,
    required this.isPhrases,
    required this.audioPlayerService,
  }) : super(key: key);

  @override
  _SearchResultsPageState createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  late List<Map<String, String>> cards;
  int currentIndex = 0;
  SwiperController swiperController = SwiperController();
  bool _pathsProcessed = false;
  bool assetsCheckCompleted = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final updateAssetsService =
          Provider.of<UpdateAssetsService>(context, listen: false);

      // Check if assets are up-to-date
      if (!updateAssetsService.assetsIsUpToDate.value) {
        // Use a delayed Future to ensure the navigation happens after the build phase
        Future.delayed(Duration.zero, () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const DownloadPage(),
            ),
          );
        });
      } else {
        // Await the result of buildPhrasesCard or buildSentencesCard
        if (widget.isPhrases) {
          cards = (await buildPhrasesCard())
              .where((card) => widget.name.contains(card['zh']))
              .toList();
        } else {
          cards = (await buildSentencesCard())
              .where((card) => widget.name.contains(card['zh']))
              .toList();
        }

        // Process the card paths once the data is available
        _processCardPaths();

        setState(() {
          assetsCheckCompleted = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!assetsCheckCompleted) {
      // Show a loading indicator or empty container while assets are being checked
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;

    final double appbarHeight = contextHeight * 0.08;
    final double navbarHeight = contextHeight * 0.1;
    final double availableHeight = contextHeight - appbarHeight - navbarHeight;
    final double imageHeight = availableHeight * 0.32;
    final double tileHeight = availableHeight * 0.08;
    if (cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.red,
        ),
        body: const Center(
          child: Text("No matching results found."),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: appbarHeight,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.red,
        flexibleSpace: Container(
          margin: EdgeInsets.only(top: contextHeight * 0.02),
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment.end, // Align buttons to the right
            children: [
              Expanded(
                child: Container(
                  alignment: Alignment.centerLeft,
                  margin: const EdgeInsets.only(left: 10),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_sharp,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ),
              Container(
                alignment: Alignment.center,
                child: const Image(
                  image: AssetImage("assets/backgrounds/Home_KasihLogo.png"),
                ),
              ),
              Expanded(
                child: Container(
                  alignment: Alignment.centerRight,
                  margin: EdgeInsets.only(right: contextHeight * 0.02),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.end, // Align buttons to the right
                    children: [
                      // Conditionally show the Information button
                      IconButton(
                        icon: Icon(
                          Icons.info,
                          size: contextWidth * 0.07,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const TutorialPage()),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: CardsLayout(
          cards: cards,
          currentIndex: currentIndex,
          onIndexChanged: (index) {
            setState(() {
              currentIndex = index;
            });
          },
          swiperController: swiperController,
          contextWidth: contextWidth,
          imageHeight: imageHeight,
          tileHeight: tileHeight,
          audioPlayerService: widget.audioPlayerService,
        ),
      ),
    );
  }

  void _processCardPaths() async {
    if (_pathsProcessed) return; // Exit if already processed

    Directory appDocDir = await getApplicationDocumentsDirectory();
    String appDocPath = appDocDir.path;

    // Use a post-frame callback to avoid calling setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        for (var card in cards) {
          card['urlImage'] = path.join(appDocPath, card['urlImage']!);
          card['zh_voice'] = path.join(appDocPath, card['zh_voice']!);
          card['id_voice'] = path.join(appDocPath, card['id_voice']!);
          card['en_voice'] = path.join(appDocPath, card['en_voice']!);
          card['tai_voice'] = path.join(appDocPath, card['tai_voice']!);
        }
      });

      _pathsProcessed = true; // Mark as processed
    });
  }
}
