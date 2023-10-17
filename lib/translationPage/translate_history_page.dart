//below is the Translate History new page,it will show the all the translate history in new page
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gzx_dropdown_menu/gzx_dropdown_menu.dart';
import '../translation_record.dart';
import '/homePage/home_page.dart';
import '../control_page_and_auth.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:gzx_dropdown_menu/gzx_dropdown_menu.dart';
import 'translate_main_page.dart';
import 'package:flutter/foundation.dart';

class TranslateHistoryPage extends StatefulWidget {
  final List<TranslationRecord> translationHistory;
  final String? translatedText = globalTranslatedText;
  // TranslateHistoryPage(this.translationHistory, {super.key});
  TranslateHistoryPage({Key? key, required this.translationHistory}) : super(key: key);
  @override
  State<TranslateHistoryPage> createState() => _TranslateHistoryPageState();
}

class _TranslateHistoryPageState extends State<TranslateHistoryPage> {
  @override
  void initState() {
    super.initState();
  }

  void deleteitem(int index) {
    if (index >= 0 && index < widget.translationHistory.length) {
      setState(() {
        widget.translationHistory.removeAt(index);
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Translate'),
        centerTitle:true,
        actions: [
          IconButton(
            icon: const Icon(Icons.grade_outlined),
            onPressed: (){},
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Container(
            margin: const EdgeInsets.only(top: 20.0, left: 10.0),
            alignment: Alignment.centerLeft,
            child: const Text(
              'Translate History',
              style: TextStyle(
                fontSize: 24.0,
              ),
            ),
          ),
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
                    itemCount: widget.translationHistory.length,
                    itemBuilder: (BuildContext context, int index) {
                      TranslationRecord record = widget.translationHistory[index];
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
                                      fontSize: 16.0,
                                    color: Colors.black),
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
                                    icon: const Icon(Icons.grade_outlined),
                                    onPressed: () {
                                      // showAlertDialog(context, index);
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
