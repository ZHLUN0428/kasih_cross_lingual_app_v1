import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controls/control_audio_transHistory.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fluttertoast/fluttertoast.dart';

class IndexedTranslationRecord {
  final int index;
  final TranslationRecord record;

  IndexedTranslationRecord(this.index, this.record);
}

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

  List<IndexedTranslationRecord> favoriteItems = [];

  @override
  void initState() {
    super.initState();
    loadFavoriteItems();
  }

  void loadFavoriteItems() {
    favoriteItems = [];
    List<TranslationRecord> starredTranslations =
        widget.translationControl.starredTranslations;
    for (int i = 0; i < starredTranslations.length; i++) {
      favoriteItems.add(IndexedTranslationRecord(i, starredTranslations[i]));
    }
    favoriteItems = favoriteItems.reversed.toList();
    setState(() {});
  }

  void deleteItem(int index) {
    setState(() {
      favoriteItems.removeAt(index);
    });
  }

  void showAlertDialog(
      BuildContext context, int index, TranslationRecord input) {
    // Init
    AlertDialog dialog = AlertDialog(
      title: Text("TRANS_FAVORITE_DELETE_DIALOG_TITLE".tr()),
      content: Text("TRANS_FAVORITE_DELETE_DIALOG_BODY".tr()),
      actions: [
        ElevatedButton(
            child: Text("ALERT_CANCEL".tr()),
            onPressed: () {
              Navigator.pop(context);
            }),
        ElevatedButton(
            child: Text("ALERT_DELETE".tr()),
            onPressed: () {
              deleteItem(index);
              widget.translationControl.removeStarred(input);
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
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaleFactor;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'TRANS_FAVORITE_APPBAR'.tr(),
          style: const TextStyle(
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.red,
      ),
      body: Padding(
        padding: EdgeInsets.only(
            top: contextHeight * 0.02), // Margin from the top of AppBar
        child: Column(
          children: <Widget>[
            favoriteItems.isEmpty
                ? Expanded(
                    child: Center(
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          "TRANS_NO_FAVORITE".tr(),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  )
                : Expanded(
                    child: ListView.separated(
                      separatorBuilder: (context, index) => SizedBox(
                        height: contextHeight * 0.02,
                      ),
                      itemCount: favoriteItems.length,
                      itemBuilder: (BuildContext context, int index) {
                        IndexedTranslationRecord indexedRecord =
                            favoriteItems[index];
                        TranslationRecord record = indexedRecord.record;
                        return Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: contextWidth *
                                  0.03), // Add margin from the sides
                          child: IntrinsicHeight(
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              margin: EdgeInsets.symmetric(
                                  horizontal: contextWidth *
                                      0.03), // Add margin inside the border
                              padding: EdgeInsets.only(
                                top: contextHeight * 0.01,
                                bottom: contextHeight * 0.01,
                                left: contextWidth * 0.05,
                                right: contextWidth * 0.05,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    record.input,
                                    style: TextStyle(
                                      fontSize: 20.0 / textScale,
                                    ),
                                  ),
                                  Container(
                                    margin: EdgeInsets.only(
                                        top: contextHeight * 0.01),
                                    child: Text(
                                      record.translatedText,
                                      style: TextStyle(
                                        fontSize: 16.0 / textScale,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      const Spacer(),
                                      InkWell(
                                        customBorder: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        onTap: () {
                                          widget.translationControl.play(
                                              indexedRecord.index, context);
                                          print("index: $index");
                                        },
                                        splashColor: Colors.pink[50],
                                        child: Icon(
                                          Icons.volume_up,
                                          color: Colors.red[200],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      InkWell(
                                        customBorder: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        onTap: () {
                                          Clipboard.setData(ClipboardData(
                                            text: record.translatedText,
                                          ));
                                          Fluttertoast.showToast(
                                            msg: 'TRANS_COPY_MESSAGE'.tr(),
                                            toastLength: Toast.LENGTH_SHORT,
                                            gravity: ToastGravity.BOTTOM,
                                            timeInSecForIosWeb: 1,
                                            backgroundColor: Color.fromARGB(
                                                255, 104, 103, 103),
                                            textColor: Colors.white,
                                            fontSize: 16.0,
                                          );
                                        },
                                        child: Icon(
                                          Icons.copy,
                                          color: Colors.red[200],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      InkWell(
                                        customBorder: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        onTap: () {
                                          showAlertDialog(
                                              context, index, record);
                                        },
                                        child: Icon(
                                          Icons.delete_outline,
                                          color: Colors.red[200],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
