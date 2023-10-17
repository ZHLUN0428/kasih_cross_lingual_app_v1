import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../controls/control_page_and_auth.dart';
import '../controls/control_audio_transHistory.dart';
import 'translate_history_page.dart';
import 'mi2sApis/socket_tts.dart';
import 'mi2sApis/translate.dart';

//initial dropdown_menu content,left right list are both same

String? globalTranslatedText;
bool istranslating = false;

class TranslateMainPage extends StatefulWidget {
  final IndexControl currentPage;
  final AudioPlayRecordController audioControl;
  final TranslationRecordControl translationControl;
  const TranslateMainPage(
      {super.key,
      required this.currentPage,
      required this.audioControl,
      required this.translationControl});
  @override
  State<TranslateMainPage> createState() => _TranslateMainPageState();
}

class _TranslateMainPageState extends State<TranslateMainPage> {
  final textTranslateTextController = TextEditingController();
  Future<String?>? translatedtext;
  FocusNode focusnode = FocusNode();
  String bottomTranslatedText = "";
  List<String> userinputlist = [];

  String fromLanguage = "id";
  String toLanguage = "tai";

  //將輸入丟進translate function 做翻譯
  Future<String> translatefun(String input) async {
    String? tempTranslated;
    // 在這邊 refresh 這樣讓使用這感覺很快
    widget.translationControl.setCurrentInput(input);
    refresh();

    if (fromLanguage == toLanguage) {
      tempTranslated = "";
    } else {
      tempTranslated = await translate(
          input,
          widget.audioControl.getFromLanguage(),
          widget.audioControl.getToLanguage());
// 等翻譯完之後也要refresh 一次
      widget.translationControl.setCurrentTranslation(tempTranslated);
      refresh();
      String audioPath = 'None';
      try {
        Text2Speech tts = Text2Speech();
        audioPath = await tts.connect(tempTranslated, toLanguage);
      } catch (error) {
        debugPrint("socket unreachable");
        audioPath = 'None';
      }
      TranslationRecord translationRecord = TranslationRecord(
          input: input,
          translatedText: tempTranslated,
          targetLanguage: toLanguage,
          audioPath: audioPath);

      widget.translationControl.append(translationRecord);
    }
    return tempTranslated;
  }

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaleFactor;
    List<DropdownMenuItem<String>> languageSet = _buildLanguageSet();
    // final double translateTextMargin = contextWidth * 0.05;

    // TODO 目前就這樣寫，目標找到好的方法把他變更快
    bottomTranslatedText = widget.translationControl.getCurrentTranslation();
    textTranslateTextController.text =
        widget.translationControl.getCurrentInput();
    Map<String, String> languageListMap = {
      "id": 'TRANS_LANGUAGE_IDN'.tr(),
      "zh": 'TRANS_LANGUAGE_ZH'.tr(),
      "tai": 'TRANS_LANGUAGE_TAI'.tr(),
      "en": 'TRANS_LANGUAGE_EN'.tr()
    };

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () async {
        // MediaQuery.of(context).viewInsets.bottom 偵測鍵盤是否起來
        if (MediaQuery.of(context).viewInsets.bottom != 0) {
          // 如果鍵盤在的話就收起來
          FocusManager.instance.primaryFocus?.unfocus();
          // 收起來之後看看是否需要翻譯
          if (textTranslateTextController.text.isNotEmpty) {
            await translatefun(textTranslateTextController.text).then((value) {
              bottomTranslatedText = value.toString();
            });
          }
        }
      },
      onPanCancel: () async {},
      child: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.only(
              left: contextWidth * 0.05, right: contextWidth * 0.05),
          child: Column(
            children: <Widget>[
              //language translate icon
              Card(
                elevation: 0,
                child: Container(
                  margin: const EdgeInsets.only(top: 10),
                  alignment: Alignment.center,
                  width: double.infinity,
                  height: contextHeight * 0.05,
                  child: Row(
                    children: <Widget>[
                      //左邊下拉式選單
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: DropdownButton<String>(
                            value: widget.audioControl.getFromLanguage(),
                            items: languageSet,
                            //let the dropdown_menu title border transparent
                            underline: Container(
                              decoration: const BoxDecoration(
                                border: Border(
                                    bottom:
                                        BorderSide(color: Colors.transparent)),
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                fromLanguage = value.toString();
                                widget.audioControl
                                    .setfromLanguage(fromLanguage);
                              });
                            },
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.compare_arrows_sharp),
                        onPressed: () {
                          setState(() {
                            widget.audioControl.swapLanguage();
                          });
                        },
                      ),
                      //右邊下拉式選單
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: DropdownButton<String>(
                            value: widget.audioControl.getToLanguage(),
                            items: languageSet,
                            //let the dropdown_menu title border transparent
                            underline: Container(
                              decoration: const BoxDecoration(
                                border: Border(
                                    bottom:
                                        BorderSide(color: Colors.transparent)),
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                toLanguage = value.toString();
                                widget.audioControl.setToLanguage(toLanguage);
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              //Enter Text here
              Container(
                // alignment:Alignment.center,
                margin: const EdgeInsets.only(top: 10),
                width: double.infinity,
                height: contextHeight * 0.24,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.0),
                  color: Colors.grey[300],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 8.0),
                        child: Text(
                          languageListMap[
                              widget.audioControl.getFromLanguage()]!,
                          style: TextStyle(
                              fontSize: 16 / textScale, color: Colors.red),
                        )),
                    TextField(
                      controller: textTranslateTextController,
                      decoration: InputDecoration(
                        hintText: 'TRANS_TXTINPUT'.tr(),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.only(left: 15.0),
                      ),
                      style: TextStyle(fontSize: 16 / textScale),
                      focusNode: focusnode,
                      onSubmitted: (ui) async {
                        translatefun(ui);
                      },
                    ),
                    Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 8.0),
                        child: Text(
                          languageListMap[widget.audioControl.getToLanguage()]!,
                          style: TextStyle(
                              fontSize: 16 / textScale, color: Colors.red),
                        )),
                    // 重新更改成，如果有翻譯的話，就會在這邊呈現，字串初始化會在 build method 中實現，所以不用擔心刪除字串
                    Container(
                        // margin: EdgeInsets.only(left: translateTextMargin),
                        padding: const EdgeInsets.only(left: 15.0),
                        child: Text(bottomTranslatedText))
                  ],
                ),
              ),
              //Translate History
              Container(
                margin: EdgeInsets.only(top: contextHeight * 0.02),
                child: Row(
                  children: <Widget>[
                    Text(
                      'TRANS_HISTORY_TXT'.tr(),
                      style: TextStyle(fontSize: 20 / textScale),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.schedule),
                      onPressed: () {
                        Widget itemHolder = TranslateHistoryPage(
                          translationControl: widget.translationControl,
                          currentPage: widget.currentPage,
                        );
                        widget.currentPage.pagePush(context.widget, itemHolder);
                      },
                    ),
                  ],
                ),
              ),
              //Translation history listview
              Container(
                alignment: Alignment.center,
                child: Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.35,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: ListView.builder(
                      itemCount: widget.translationControl.length(),
                      itemBuilder: (BuildContext context, int index) {
                        int reverseIndex =
                            (widget.translationControl.length() - 1) - index;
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
                                widget.translationControl
                                    .getItem(reverseIndex)
                                    .input,
                                textAlign: TextAlign.start,
                              ),
                              subtitle: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      widget.translationControl
                                          .getItem(reverseIndex)
                                          .translatedText,
                                      style: TextStyle(
                                        fontSize: 16.0 / textScale,
                                        color: Colors.black,
                                        // fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(Icons.volume_up),
                                    onPressed: () {
                                      widget.translationControl
                                          .play(reverseIndex);
                                    },
                                  ),
                                  IconButton(
                                    icon: widget.translationControl
                                            .isStarred(reverseIndex)
                                        ? const Icon(Icons.grade_sharp)
                                        : const Icon(Icons.grade_outlined),
                                    onPressed: () {
                                      setState(() {
                                        widget.translationControl
                                            .togglestarIcon(reverseIndex);
                                      });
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
            ],
          ),
        ),
      ),
    );
  }

  List<DropdownMenuItem<String>> _buildLanguageSet() {
    return [
      DropdownMenuItem<String>(
          value: "id",
          child: Text(
            "TRANS_LANGUAGE_IDN".tr(),
          )),
      DropdownMenuItem<String>(
          value: "en",
          child: Text(
            "TRANS_LANGUAGE_EN".tr(),
          )),
      DropdownMenuItem<String>(
          value: "zh",
          child: Text(
            "TRANS_LANGUAGE_ZH".tr(),
          )),
      DropdownMenuItem<String>(
          value: "tai",
          child: Text(
            "TRANS_LANGUAGE_TAI".tr(),
          )),
    ];
  }

  refresh() {
    setState(() {});
  }
}
