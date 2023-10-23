import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controls/control_audio_transHistory.dart';
import 'translate_main_page.dart';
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
      setState(() {
      });
    }
  }

  void deleteitem(int index) {
    if (index >= 0 && index < favoriteItems.length) {
      widget.translationControl.setStarred(index,false);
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
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Translate',
          style:TextStyle(
            color:Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.red,
      ),
      body: Column(
        children: <Widget>[
          Container(
            margin:const EdgeInsets.only(top:20.0,left:10.0),
            alignment: Alignment.centerLeft,
            child: Text(
              'Favorites',
              style: TextStyle(
                fontSize: 24 / textScale,
              ),
            ),
          ),
          Container(
            alignment: Alignment.center,
            child: Container(
              margin: EdgeInsets.only(
                  left: contextWidth * 0.03, right: contextWidth * 0.03,top: contextHeight*0.02),
              height: MediaQuery.of(context).size.height * 0.7,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: ListView.separated(
                  separatorBuilder: (context, index) => SizedBox(
                    height: contextHeight * 0.02,
                  ),
                  itemCount: favoriteItems.length,
                  itemBuilder: (BuildContext context, int index) {
                    TranslationRecord record = favoriteItems[index];
                    return IntrinsicHeight(
                      child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          padding: EdgeInsets.only(
                              top: contextHeight * 0.01,
                              bottom: contextHeight * 0.01,
                              left: contextWidth * 0.05,
                              right: contextWidth * 0.05),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                record.input,
                                style: TextStyle(
                                  fontSize: 20.0 / textScale,
                                  // fontWeight: FontWeight.w900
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
                                    // fontWeight: FontWeight.bold,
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
                                        widget.translationControl
                                            .play(index);
                                      },
                                      splashColor: Colors.pink[50],
                                      child: Icon(
                                        Icons.volume_up,
                                        color: Colors.red[200],
                                      )),
                                  SizedBox(width:10),
                                  InkWell(
                                      customBorder: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(10),
                                      ),
                                      onTap: () {
                                      },
                                      child: Icon(
                                        Icons.copy,
                                        color: Colors.red[200],
                                      )),
                                  SizedBox(width:10),
                                  InkWell(
                                    customBorder:RoundedRectangleBorder(
                                      borderRadius:
                                        BorderRadius.circular(10),
                                    ),
                                    onTap:(){
                                      setState(() {
                                        showAlertDialog(context, index);
                                      });
                                    },
                                    child: Icon(
                                      Icons.delete_outline,
                                      color:Colors.red[200],
                                    ),
                                  ),
                                ],
                              )
                            ],
                          )),
                    );
                  }),
            ),
          ),
        ],
      ),
    );
  }
}
