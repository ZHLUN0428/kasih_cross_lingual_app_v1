// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';

import 'package:easy_localization/easy_localization.dart';

// import 'controls/control_page_and_auth.dart';

import 'widgets/play_language_voice.dart';
import 'data/cards_list_data.dart';
import 'phrases.dart';

class UsefulPhrases extends StatefulWidget {
  const UsefulPhrases({super.key, required this.path, required this.audioPlayerService});

  final List<String> path;
  final AudioPlayerService audioPlayerService;

  @override
  State<UsefulPhrases> createState() => _UsefulPhrasesState();
}

class _UsefulPhrasesState extends State<UsefulPhrases> {
  final double listMargin = 20.0;

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;

    final double contextWidth = MediaQuery.of(context).size.width;

    final double appbarHeight = contextHeight * 0.08;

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
      appBar: AppBar(
        toolbarHeight: appbarHeight,
        backgroundColor: Colors.red,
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
