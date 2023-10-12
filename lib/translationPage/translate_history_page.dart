//below is the Translate History icon 's new page,it will show the all the translate history in new page

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'translate_main_page.dart';
import '../controls/control_audio_player.dart';
import '../controls/control_page_and_auth.dart';

class TranslateHistoryPage extends StatefulWidget {
  final IndexControl currentPage;
  final TranslationRecordControl translationControl;
  final String? translatedText = globalTranslatedText;
  // TranslateHistoryPage(this.translationHistory, {super.key});
  TranslateHistoryPage(
      {Key? key, required this.translationControl, required this.currentPage})
      : super(key: key);
  @override
  State<TranslateHistoryPage> createState() => _TranslateHistoryPageState();
}

class _TranslateHistoryPageState extends State<TranslateHistoryPage> {
  @override
  void initState() {
    super.initState();
  }

  void deleteitem(int index) {
    if (index >= 0 && index < widget.translationControl.length()) {
      setState(() {
        widget.translationControl.remove(index);
      });
      // Navigator.pop(context, true);
    }
  }

  //press delete item will show the delete alert dialog，and below is the delete alert dialog implementation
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

  //translate history page implementation
  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaleFactor;
    return Column(
      children: <Widget>[
        Container(
          margin: const EdgeInsets.only(top: 20.0, left: 10.0),
          alignment: Alignment.centerLeft,
          child: Text(
            'Translate History',
            style: TextStyle(
              fontSize: 24 / textScale,
            ),
          ),
        ),
        SingleChildScrollView(
          child: Container(
            alignment: Alignment.center,
            child: Container(
              margin: EdgeInsets.only(top: contextHeight * 0.05),
              width: double.infinity,
              height: contextHeight * 0.65,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: ListView.builder(
                  itemCount: widget.translationControl.length(),
                  itemBuilder: (BuildContext context, int index) {
                    int reverseIndex =
                        (widget.translationControl.length() - 1) - index;
                    TranslationRecord record =
                        widget.translationControl.getItem(reverseIndex);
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
                                style: TextStyle(
                                    fontSize: 16 / textScale,
                                    color: Colors.black),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.volume_up),
                                onPressed: () {
                                  widget.translationControl.play(reverseIndex);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.content_copy_outlined),
                                onPressed: () {},
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () {
                                  showAlertDialog(context, reverseIndex);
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
    );
  }
}
