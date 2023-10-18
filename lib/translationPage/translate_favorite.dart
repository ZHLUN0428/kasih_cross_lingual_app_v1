import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controls/control_audio_transHistory.dart';

class FavoritePage extends StatefulWidget {
  final TranslationRecordControl translationControl;

  const FavoritePage({super.key, required this.translationControl});
  // const FavoritePage({super.key});
  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  final TextEditingController textTranslateTextController =
      TextEditingController();
  List<TranslationRecord> favoriteItems = [];
  @override
  void initState() {
    super.initState();
    for (int i = 0;
        i < widget.translationControl.translationHistory.length;
        i++) {
      if (widget.translationControl.isStarred(i)) {
        favoriteItems.add(widget.translationControl.translationHistory[i]);
      }
    }
  }

  void deleteitem(int index) {
    if (index >= 0 && index < favoriteItems.length) {
      setState(() {
        favoriteItems.removeAt(index);
      });
      // Navigator.pop(context, true);
    }
  }

  showAlertDialog(BuildContext context, int index) {
    // Init
    AlertDialog dialog = AlertDialog(
      title: const Text("Delete this translation?"),
      content: const Text(
          "Are you sure you want to delete this translation? You can't undo this action."),
      actions: [
        ElevatedButton(
            child: const Text("CANCEL"),
            onPressed: () {
              Navigator.pop(context);
            }),
        ElevatedButton(
            child: const Text("DELETE"),
            onPressed: () {
              deleteitem(index);
              Navigator.pop(context);
            }),
      ],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
    );

    // Show the dialog
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return dialog;
        });
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('Translation History :${widget.translationControl}');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Translate'),
        centerTitle: true,
      ),
      body: Column(
        children: <Widget>[
          // Container(
          //   margin: const EdgeInsets.only(top: 20.0, left: 10.0),
          //   alignment: Alignment.centerLeft,
          //   child: const Text(
          //     'Translate History',
          //     style: TextStyle(
          //       fontSize: 24.0,
          //     ),
          //   ),
          // ),
          SingleChildScrollView(
            child: Container(
              alignment: Alignment.center,
              child: Container(
                margin: EdgeInsets.only(top: 20.0.h),
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: ListView.builder(
                    itemCount: favoriteItems.length,
                    itemBuilder: (BuildContext context, int index) {
                      TranslationRecord record = favoriteItems[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8.0, horizontal: 16.0),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: ListTile(
                            title: Text(
                              record.input,
                              textAlign: TextAlign.start,
                            ),
                            subtitle: Row(
                              children: <Widget>[
                                Text(
                                  record.translatedText,
                                  textAlign: TextAlign.start,
                                  style: const TextStyle(
                                      fontSize: 16.0, color: Colors.black),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.volume_up),
                                  onPressed: () {},
                                ),
                                IconButton(
                                  icon: const Icon(Icons.content_copy_outlined),
                                  onPressed: () {},
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () {
                                    showAlertDialog(context, index);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
