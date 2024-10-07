import 'dart:io';
import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/functions/card_layout.dart';
import 'package:kasih_cross_lingual_app/functions/play_language_voice.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:kasih_cross_lingual_app/main.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/card_result.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'card_function.dart';
import '../../../../../controls/control_page_and_auth.dart';
import 'package:path/path.dart' as path;
import 'package:flutter_spinkit/flutter_spinkit.dart';

class Sentences extends StatefulWidget {
  const Sentences({
    super.key,
    required this.currentPage,
    required this.category,
    required this.audioPlayerService,
    this.search = false,
    this.name = const [],
  });
  final String category;
  final IndexControl currentPage;
  final AudioPlayerService audioPlayerService;
  final bool search;
  final List<String> name;

  @override
  State<Sentences> createState() => _SentencesState();
}

class _SentencesState extends State<Sentences> {
  late List<Map<String, String>> cards = [];
  int currentIndex = 0;
  SwiperController swiperController = SwiperController();
  bool _pathsProcessed = false;
  bool isLoading = true;
  @override
  void initState() {
    super.initState();
    for (var card in cards) {
      precacheImage(AssetImage(card['urlImage']!), context);
    }
    if (widget.search) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                SearchResultsPage(
              name: widget.name,
              audioPlayerService: widget.audioPlayerService,
              isPhrases: false,
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            transitionDuration: const Duration(
                milliseconds: 400), // Subtle fade effect duration
          ),
        );
      });
    } else {
      cards = buildSentencesCard()
          .where((card) => card['category'] == widget.category)
          .toList();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<inCardState>(context, listen: false).setInCardsLayout(true);
    });
    _processCardPaths();
  }

  void _processCardPaths() async {
    if (_pathsProcessed) return; // Exit if already processed

    Directory appDocDir = await getApplicationDocumentsDirectory();
    String appDocPath = appDocDir.path;

    setState(() {
      for (var card in cards) {
        // Update image path
        card['urlImage'] = path.join(appDocPath, card['urlImage']!);

        // Update audio paths
        card['zh_voice'] = path.join(appDocPath, card['zh_voice']!);
        card['id_voice'] = path.join(appDocPath, card['id_voice']!);
        card['en_voice'] = path.join(appDocPath, card['en_voice']!);
        card['tai_voice'] = path.join(appDocPath, card['tai_voice']!);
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
      return Container();
    }

    return Padding(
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
    );
  }
}
