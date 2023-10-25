<<<<<<< HEAD
//below is the Translate History icon 's new page,it will show the all the translate history in new page

// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../controls/control_audio_transHistory.dart';
import '../controls/control_page_and_auth.dart';

class TranslateHistoryPage extends StatefulWidget {
  final IndexControl currentPage;
  final TranslationRecordControl translationControl;

  // TranslateHistoryPage(this.translationHistory, {super.key});
  const TranslateHistoryPage(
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
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    return Column(
      children: <Widget>[
        Container(
          margin: const EdgeInsets.only(top: 20.0, left: 10.0),
          alignment: Alignment.centerLeft,
          child: Text(
            'TRANS_HISTORY_TXT'.tr(),
            style: TextStyle(
              fontSize: 24 / textScale,
            ),
          ),
        ),
        Container(
          alignment:Alignment.center,
          child: Container(
            margin: EdgeInsets.only(
              left:contextWidth * 0.03,right: contextWidth * 0.03,top:contextHeight*0.02),
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: ListView.separated(
                separatorBuilder: (context,index) => SizedBox(
                  height:contextHeight*0.02,
                ),
                itemCount: widget.translationControl.length(),
                itemBuilder: (BuildContext context, int index) {
                  int reverseIndex =
                      (widget.translationControl.length() - 1) - index;
                  return IntrinsicHeight(
                    child: Container(
                      decoration: BoxDecoration(
                        border:Border.all(color:Colors.grey),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      padding: EdgeInsets.only(
                        top:contextHeight * 0.01,
                        bottom: contextHeight * 0.01,
                        left:contextWidth * 0.05,
                        right:contextWidth * 0.05),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.translationControl
                                .getItem(reverseIndex)
                                .input,
                            style: TextStyle(
                              fontSize: 20.0 / textScale,
                              // fontWeight:FontWeight.w900
                            ),
                          ),
                          Container(
                            margin:EdgeInsets.only(
                              top:contextHeight*0.01),
                            child:Text(
                              widget.translationControl
                                  .getItem(reverseIndex)
                                  .translatedText,
                              style: TextStyle(
                                fontSize: 16.0/textScale,
                                color:Colors.black,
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
                                onTap:(){
                                  widget.translationControl
                                    .play(reverseIndex);
                                },
                                splashColor:Colors.pink[50],
                                child: Icon(
                                  Icons.volume_up,
                                  color:Colors.red[200],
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
                                customBorder: RoundedRectangleBorder(
                                  borderRadius:
                                    BorderRadius.circular(10),
                                ),
                                onTap:(){
                                  setState(() {
                                    widget.translationControl
                                        .togglestarIcon(reverseIndex);
                                  });
                                },
                                child: Icon(
                                  widget.translationControl
                                      .isStarred(reverseIndex)
                                      ?Icons.grade_sharp
                                      :Icons.grade_outlined,
                                  color:Colors.red[200],
                                )),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
          ),
        )
      ],
    );
  }
}
=======
//below is the Translate History icon 's new page,it will show the all the translate history in new page

// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import '../controls/control_audio_transHistory.dart';
import '../controls/control_page_and_auth.dart';

class TranslateHistoryPage extends StatefulWidget {
  final IndexControl currentPage;
  final TranslationRecordControl translationControl;

  // TranslateHistoryPage(this.translationHistory, {super.key});
  const TranslateHistoryPage(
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
        borderRadius: BorderRadius.circular(20.0),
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
            'TRANS_HISTORY_TXT'.tr(),
            style: TextStyle(
              fontSize: 24 / textScale,
            ),
          ),
        ),
        Container(
          alignment:Alignment.center,
          child:Container(
            margin: EdgeInsets.only(
              top: contextHeight*0.02,left:contextWidth*0.03,right:contextWidth*0.03),
            height: MediaQuery.of(context).size.height*0.35,
            decoration: BoxDecoration(
              borderRadius:BorderRadius.circular(10.0),
            ),
            child:ListView.separated(
                separatorBuilder: (context, index) => SizedBox(
                  height: contextHeight * 0.02,
                ),
                itemCount: widget.translationControl.length(),
                itemBuilder: (BuildContext context, int index){
                  int reverseIndex = (widget.translationControl.length()-1)-index;
                  return IntrinsicHeight(
                    child:Container(
                      decoration: BoxDecoration(
                        border:Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      padding:EdgeInsets.only(
                        top:contextHeight*0.01,
                        bottom: contextHeight * 0.01,
                        left: contextWidth * 0.05,
                        right: contextWidth * 0.05),
                      child:Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.translationControl.getItem(reverseIndex).input,
                            style:TextStyle(
                              fontSize:20.0 / textScale,
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.only(
                              top:contextHeight*0.01),
                            child:Text(
                              widget.translationControl.getItem(reverseIndex).translatedText,
                              style:TextStyle(
                                fontSize: 16.0  / textScale,
                                color:Colors.black,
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
                                onTap: (){
                                  widget.translationControl.play(reverseIndex);
                                },
                                splashColor: Colors.pink[50],
                                child:Icon(
                                  Icons.volume_up,
                                  color:Colors.red[200],
                                )),
                              const SizedBox(width:16),
                              InkWell(
                                  customBorder: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(10),
                                  ),
                                  onTap: (){
                                    final copytext = widget.translationControl.getItem(reverseIndex).translatedText;
                                    Clipboard.setData(ClipboardData(text: copytext));
                                  },
                                  child: Icon(
                                    Icons.content_copy,
                                    color: Colors.red[200],
                                  )),
                              const SizedBox(width:16),
                              InkWell(
                                  customBorder: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(10),
                                  ),
                                  onTap: (){
                                    setState(() {
                                      widget.translationControl
                                          .togglestarIcon(reverseIndex);
                                    });
                                  },
                                  child: Icon(
                                    widget.translationControl
                                        .isStarred(reverseIndex)
                                        ? Icons.grade_sharp
                                        :Icons.grade_outlined,
                                    color: Colors.red[200],
                                  )),
                            ],
                          )
                        ],
                      )
                    ),
                  );
                }
            ),
          ),
        ),
        // Expanded(
        //   child: ListView.builder(
        //       itemCount: widget.translationControl.length(),
        //       itemBuilder: (BuildContext context, int index) {
        //         int reverseIndex =
        //             (widget.translationControl.length() - 1) - index;
        //         TranslationRecord record =
        //             widget.translationControl.getItem(reverseIndex);
        //         return Padding(
        //           padding: const EdgeInsets.symmetric(
        //               vertical: 8.0, horizontal: 16.0),
        //           child: Container(
        //             decoration: BoxDecoration(
        //               border: Border.all(color: Colors.grey),
        //               borderRadius: BorderRadius.circular(10.0),
        //             ),
        //             child: ListTile(
        //               title: Text(
        //                 record.input,
        //                 textAlign: TextAlign.start,
        //               ),
        //               subtitle: Row(
        //                 children: <Widget>[
        //                   Text(
        //                     record.translatedText,
        //                     textAlign: TextAlign.start,
        //                     style: TextStyle(
        //                         fontSize: 16 / textScale, color: Colors.black),
        //                   ),
        //                   const Spacer(),
        //                   IconButton(
        //                     icon: const Icon(Icons.volume_up),
        //                     onPressed: () {
        //                       widget.translationControl.play(reverseIndex);
        //                     },
        //                   ),
        //                   IconButton(
        //                     icon: const Icon(Icons.content_copy_outlined),
        //                     onPressed: () {},
        //                   ),
        //                   Icon(
        //                     widget.translationControl
        //                         .isStarred(reverseIndex)
        //                         ? Icons.grade_sharp
        //                         : Icons.grade_outlined,
        //                   )
        //                 ],
        //               ),
        //             ),
        //           ),
        //         );
        //       }),
        // )
      ],
    );
  }
}
>>>>>>> 1855427f0361b58b28fd1f2ba03f71020b627075
