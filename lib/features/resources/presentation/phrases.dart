import 'dart:io';
import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/app/appBar.dart';
import 'package:kasih_cross_lingual_app/core/update/update_assets_service.dart';
import '../models/in_card_state.dart';
import 'card_tutorial.dart';
import 'widgets/card_layout.dart';
import 'widgets/play_language_voice.dart';
import 'package:card_swiper/card_swiper.dart';
//import 'package:kasih_cross_lingual_app/main.dart';
// import 'package:kasih_cross_lingual_app/resourcePage/searchPage/card_result.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../models/card_function.dart';
// import '../../../../../controls/control_page_and_auth.dart';
import 'package:path/path.dart' as path;
import 'package:flutter_spinkit/flutter_spinkit.dart';

class Phrases extends StatefulWidget {
  const Phrases({
    super.key,
    required this.type,
    required this.category,
    required this.audioPlayerService,
    this.search = false,
    this.name = const [],
  });
  final String type;
  final String category;
  final AudioPlayerService audioPlayerService;
  final bool search;
  final List<String> name;

  @override
  State<Phrases> createState() => _PhrasesState();
}

class _PhrasesState extends State<Phrases> {
  late List<Map<String, String>> cards = [];
  int currentIndex = 0;
  SwiperController swiperController = SwiperController();
  bool _pathsProcessed = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    // Call async method after initState using a Future to wait for loadCards
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await loadCards(); // Ensure loadCards completes first

      // Precache images after loadCards completes
      for (var card in cards) {
        precacheImage(FileImage(File(card['urlImage']!)), context);
      }

      // If search is enabled, navigate to the SearchResultsPage
      // if (widget.search) {
      //   // ignore: use_build_context_synchronously
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     SnackBar(content: Text("Search - Under Construction")),
      //   );
      //   // Navigator.pushReplacement(
      //   //   context,
      //   //   PageRouteBuilder(
      //   //     pageBuilder: (context, animation, secondaryAnimation) =>
      //   //         SearchResultsPage(
      //   //       name: widget.name,
      //   //       audioPlayerService: widget.audioPlayerService,
      //   //       isPhrases: true,
      //   //     ),
      //   //     transitionsBuilder:
      //   //         (context, animation, secondaryAnimation, child) {
      //   //       return FadeTransition(
      //   //         opacity: animation,
      //   //         child: child,
      //   //       );
      //   //     },
      //   //     transitionDuration: const Duration(
      //   //         milliseconds: 400), // Subtle fade effect duration
      //   //   ),
      //   // );
      // }
    });

    // Set inCardState after loadCards completes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<inCardState>(context, listen: false).setInCardsLayout(true);
    });
  }

  Future<void> loadCards() async {
    List<Map<String, String>> allCards = await buildPhrasesCard(widget.type);
    setState(() {
      cards = allCards
          .where((card) => card['category'] == widget.category)
          .toList();

      print(cards);
    });
    await _processCardPaths();

    // 🔍 如果是從搜尋來的，試著定位到那張卡
    if (widget.search) {
      final targetText = widget.name.first.trim();
      print(widget.category);
      print(widget.name);
      print('Searching for card with text: $targetText');
      final idx = cards.indexWhere((c) =>
          (c['zh']?.trim() == targetText) ||
          (c['en']?.trim() == targetText) ||
          (c['id']?.trim() == targetText) ||
          (c['tai']?.trim() == targetText) ||
          (c['hakka']?.trim() == targetText));
      for (var c in cards) {
        print('🔍 Compare "${c['zh']}" (${c['zh']!.codeUnits})  vs  "$targetText" (${targetText.codeUnits})');
      }
      if (idx != -1) {
        setState(() {
          currentIndex = idx;
          print('Found target card at index: $currentIndex');
        });
      }
    }
  }

  Future<void> _processCardPaths() async {
    if (_pathsProcessed) return; // Exit if already processed

    // Get the absolute path to the app's document directory
    Directory appDocDir = await getApplicationDocumentsDirectory();
    String appDocPath = appDocDir.path;

    setState(() {
      for (var card in cards) {
        card['urlImage'] = path.join(appDocPath, card['urlImage']!);
        card['zh_voice'] = path.join(appDocPath, card['zh_voice']!);
        card['id_voice'] = path.join(appDocPath, card['id_voice']!);
        card['en_voice'] = path.join(appDocPath, card['en_voice']!);
        card['tai_voice'] = path.join(appDocPath, card['tai_voice']!);
        card['hakka_voice'] = path.join(appDocPath, card['hakka_voice']!);
      }
      isLoading = false;
    });

    _pathsProcessed = true; // Mark as processed
  }

  @override
  void deactivate() {
    Provider.of<inCardState>(context, listen: false).setInCardsLayout(false);
    super.deactivate();
  }

  @override
  void dispose() {
    widget.audioPlayerService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;

    final double appbarHeight = contextHeight * 0.08;
    final double navbarHeight = contextHeight * 0.1;

    final double availableHeight = contextHeight - appbarHeight - navbarHeight;

    final double imageHeight = availableHeight * 0.32;
    final double tileHeight = availableHeight * 0.08;

    if (isLoading) {
      return const Center(
        child: SpinKitRing(
          color: Colors.red,
          size: 50.0,
          lineWidth: 4.0,
        ),
      );
    }

    if (cards.isEmpty) {
      return Scaffold(
          appBar: buildAppBar(context),
          body: Container(),
      );
    }

    return Scaffold(
      appBar: buildAppBar(context, actions: [
        Consumer<UpdateAssetsService>(builder: (context, assetService, child) {
          if (assetService.assetsIsUpToDate.value) {
            return Container(
                margin: EdgeInsets.only(right: contextWidth * 0.03),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TutorialPage(),
                    ),
                  );
                },
                child: Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      "i",
                      style: TextStyle(
                        fontSize: MediaQuery.of(context).textScaler.scale(20),
                        color: Colors.grey[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
          return const SizedBox();
        }),
      ]),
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
}
