// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';

import 'package:easy_localization/easy_localization.dart';

import 'package:kasih_cross_lingual_app/app/appBar.dart';

// import 'controls/control_page_and_auth.dart';

import 'widgets/play_language_voice.dart';
import 'data/cards_list_data.dart';
import 'phrases.dart';
import 'package:kasih_cross_lingual_app/features/resources/presentation/search_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UsefulPhrases extends StatefulWidget {
  const UsefulPhrases({super.key, required this.path, required this.audioPlayerService});

  final List<String> path;
  final AudioPlayerService audioPlayerService;

  @override
  State<UsefulPhrases> createState() => _UsefulPhrasesState();
}

class _UsefulPhrasesState extends State<UsefulPhrases> {
  Map<String, List<String>> searchHistory = {
    'phrases': [],
    'sentences': [],
  };
  final double listMargin = 20.0;

  @override
  void initState() {
    super.initState();
    loadSearchHistory(); // Load search history when the widget is initialized
  }

  // Load search history from local storage
  Future<void> loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      // Use a unique key for the music page search history
      searchHistory[widget.path[0]] = prefs.getStringList('phrasesSearchHistory') ?? [];
    });
  }

  // Save search history to local storage
  Future<void> saveSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    // Use the same unique key to save the search history
    await prefs.setStringList('phrasesSearchHistory', searchHistory[widget.path[0]]!);
  }

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;

    final double contextWidth = MediaQuery.of(context).size.width;

    final double textScale = MediaQuery.of(context).textScaler.scale(1);

    // data list build in build widget, so it can update its translation after changing pages

    final data = getCardsListData(widget.path);

    // card build before return

    List<Widget> body = [
      for (int i = 0; i < data.length; i++)
        Column(
          children: [
            InkWell(
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: data[i].isMenu ?
                      (context) => UsefulPhrases(
                        path: [...widget.path, data[i].category],
                        audioPlayerService: widget.audioPlayerService,
                      )
                      : (context) => Phrases(
                        type: widget.path.isEmpty ? "" : widget.path[0],
                        category: data[i].category,
                        audioPlayerService: widget.audioPlayerService,
                      )
                  ),
              ),
              child: Stack(
                children: [
                  Container(
                    margin: const EdgeInsets.only(
                        bottom: 16.0), // card vertical spaces

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                          16.0), //round corner uses container to set

                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 1,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),

                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(16.0), // clip rounded corner

                      child: ColorFiltered(
                        colorFilter: const ColorFilter.mode(
                          Color.fromRGBO(
                              206, 59, 59, 0.3), // RGB color with 30% opacity

                          BlendMode
                              .srcOver, // This blend mode overlays the color
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(data[i].background), // Image

                              fit: BoxFit.cover,
                            ),
                          ),

                          height: contextHeight * 0.15, // Card height
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    // Position a child widget in a stack

                    child: Center(
                      child: Text(
                        data[i].title,
                        style: TextStyle(
                          fontSize: 24 / textScale,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
    ];

    return Scaffold(
      appBar: buildAppBar(
        context,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              print(widget.path);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SearchScreen(path: widget.path, searchHistory: searchHistory[widget.path[0]]!), // pass path to check whether it is phrases or sentences
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: body,
          ),
        ),
      )
    );
  }
}
