import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../controls/control_page_and_auth.dart';
import '../controls/control_audio_transHistory.dart';
import 'translate_history_page.dart';
import 'mi2sApis/socket_tts.dart';
import 'mi2sApis/translate.dart';
import 'package:fluttertoast/fluttertoast.dart';

//initial dropdown_menu content,left right list are both same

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
  bool _isLoading = false;
  String fromLanguage = "id";
  String toLanguage = "tai";
  @override
  void initState() {
    super.initState();
    fromLanguage = widget.audioControl.getFromLanguage();
    toLanguage = widget.audioControl.getToLanguage();
  }

  //將輸入丟進translate function 做翻譯
  Future<dynamic> translatefun(String input) async {
    setState(() {
      _isLoading = true;
    });
    String? tempTranslated;
    // 在這邊 refresh 這樣讓使用這感覺很快
    widget.translationControl.setCurrentInput(input);
    refresh();

    if (fromLanguage == toLanguage) {
      tempTranslated = "";
    } else {
      try {
        tempTranslated = await translate(
            input,
            widget.audioControl.getFromLanguage(),
            widget.audioControl.getToLanguage(),
            context);
        // 等翻譯完之後也要refresh 一次
        widget.translationControl.setCurrentTranslation(tempTranslated);
        print('{{{{{{{{{{}}}}}}}}}}');
        refresh();
        String audioPath = 'None';
        try {
          Text2Speech tts = Text2Speech();
          audioPath = await tts.connect(tempTranslated, toLanguage, context);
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
        // 結束之後重新刷新一次，這樣就可以馬上 append
        refresh();
      } on Exception catch (e) {
        debugPrint(e.toString());
      } finally {
        setState(() {
          _isLoading = false;
        });
        return tempTranslated;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);

    // List<PopupMenuEntry<String>> languageSet = _buildLanguageSet(); // Correct

    bottomTranslatedText = widget.translationControl.getCurrentTranslation();
    textTranslateTextController.text =
        widget.translationControl.getCurrentInput();
    Map<String, String> languageListMap = {
      "id": 'TRANS_LANGUAGE_IDN'.tr(),
      "zh": 'TRANS_LANGUAGE_ZH'.tr(),
      "tai": 'TRANS_LANGUAGE_TAI'.tr(),
      "en": 'TRANS_LANGUAGE_EN'.tr(),
      // "hakka": 'TRANS_LANGUAGE_HAK'.tr(),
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
        child: Stack(children: [
          Container(
            margin: EdgeInsets.only(
                top: contextHeight * 0.02,
                left: contextWidth * 0.05,
                right: contextWidth * 0.05),
            child: Column(
              children: <Widget>[
                //language translate icon
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  elevation: 1,
                  child: Container(
                    alignment: Alignment.center,
                    width: double.infinity,
                    height: 50, // Fixed height for consistency
                    child: Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween, // Ensure even spacing
                      children: <Widget>[
                        // Left dropdown
                        Expanded(
                          child: Center(
                            child: PopupMenuButton<String>(
                              onSelected: (String value) {
                                setState(() {
                                  fromLanguage = value;
                                  widget.audioControl
                                      .setfromLanguage(fromLanguage);
                                });
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment
                                    .center, // Ensures text and icon are vertically centered
                                children: [
                                  Text(
                                    languageListMap[
                                        widget.audioControl.getFromLanguage()]!,
                                    style: TextStyle(
                                      fontSize: 16,
                                    ),
                                  ),
                                  SizedBox(width: 5),
                                  Icon(Icons.arrow_drop_down),
                                ],
                              ),
                              itemBuilder: (BuildContext context) {
                                return _buildLanguageSet();
                              },
                            ),
                          ),
                        ),
                        // Swap icon (two-headed arrow)
                        Padding(
                          // Use padding to fine-tune the vertical alignment
                          padding: const EdgeInsets.symmetric(
                              vertical:
                                  2.0), // Adjust this to fine-tune vertical alignment
                          child: IconButton(
                            icon: Icon(
                              Icons.compare_arrows_sharp,
                              color: Colors.red[200],
                              size:
                                  28, // Adjust the size to make sure it’s visually balanced
                            ),
                            onPressed: () {
                              setState(() {
                                widget.audioControl.swapLanguage();
                                fromLanguage =
                                    widget.audioControl.getFromLanguage();
                                toLanguage =
                                    widget.audioControl.getToLanguage();
                                widget.translationControl.setCurrentInput("");
                                widget.translationControl
                                    .setCurrentTranslation("");
                              });
                            },
                          ),
                        ),
                        // Right dropdown
                        Expanded(
                          child: Center(
                            child: PopupMenuButton<String>(
                              onSelected: (String value) {
                                setState(() {
                                  toLanguage = value;
                                  widget.audioControl.setToLanguage(toLanguage);
                                });
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment
                                    .center, // Ensure the text and icon are vertically aligned
                                children: [
                                  Text(
                                    languageListMap[
                                        widget.audioControl.getToLanguage()]!,
                                    style: TextStyle(
                                      fontSize: 16,
                                    ),
                                  ),
                                  SizedBox(width: 5),
                                  Icon(Icons.arrow_drop_down),
                                ],
                              ),
                              itemBuilder: (BuildContext context) {
                                return _buildLanguageSet();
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
                  alignment: Alignment.center,
                  margin: const EdgeInsets.only(top: 10),
                  width: double.infinity,
                  height: contextHeight * 0.28,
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
                      SizedBox(
                        height: contextHeight * 0.07,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: TextField(
                            keyboardType: TextInputType.multiline,
                            // maxLines: 5,
                            minLines: 1,
                            controller: textTranslateTextController,
                            decoration: InputDecoration(
                              hintText: 'TRANS_TXTINPUT'.tr(),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.only(left: 15.0),
                            ),
                            style: TextStyle(fontSize: 16 / textScale),
                            focusNode: focusnode,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (ui) async {
                              translatefun(ui);
                            },
                          ),
                        ),
                      ),
                      Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8.0),
                          child: Text(
                            languageListMap[
                                widget.audioControl.getToLanguage()]!,
                            style: TextStyle(
                                fontSize: 16 / textScale, color: Colors.red),
                          )),
                      // 重新更改成，如果有翻譯的話，就會在這邊呈現，字串初始化會在 build method 中實現，所以不用擔心刪除字串
                      Container(
                          // margin: EdgeInsets.only(left: translateTextMargin),
                          padding: const EdgeInsets.only(left: 15.0),
                          height: contextHeight * 0.07,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: Text(bottomTranslatedText),
                          ))
                    ],
                  ),
                ),
                //Translate History
                Container(
                  margin: EdgeInsets.only(
                    top: contextHeight * 0.01,
                    left: contextWidth * 0.03,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'TRANS_HISTORY_TXT'.tr(),
                              style: TextStyle(fontSize: 20 / textScale),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.schedule),
                            onPressed: () {
                              Widget itemHolder = TranslateHistoryPage(
                                translationControl: widget.translationControl,
                                currentPage: widget.currentPage,
                              );
                              widget.currentPage
                                  .pagePush(context.widget, itemHolder);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                //Translation history listview
                Container(
                  alignment: Alignment.center,
                  child: Container(
                    margin: EdgeInsets.only(
                        left: contextWidth * 0.03, right: contextWidth * 0.03),
                    height: MediaQuery.of(context).size.height * 0.3,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: widget.translationControl.length() == 0
                        ? Center(
                            child: Text(
                              'TRANS_NO_TRANSLATION_HISTORY'.tr(),
                              style: const TextStyle(
                                  fontSize: 18, color: Colors.grey),
                            ),
                          )
                        : ListView.separated(
                            separatorBuilder: (context, index) => SizedBox(
                              height: contextHeight * 0.02,
                            ),
                            itemCount: widget.translationControl.length(),
                            itemBuilder: (BuildContext context, int index) {
                              int reverseIndex =
                                  (widget.translationControl.length() - 1) -
                                      index;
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.translationControl
                                            .getItem(reverseIndex)
                                            .input,
                                        style: TextStyle(
                                          fontSize: 20.0 / textScale,
                                          // fontWeight: FontWeight.w900
                                        ),
                                      ),
                                      Container(
                                        margin: EdgeInsets.only(
                                            top: contextHeight * 0.01),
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
                                      Row(
                                        children: [
                                          const Spacer(),
                                          InkWell(
                                            customBorder:
                                                RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            onTap: () {
                                              widget.translationControl
                                                  .play(reverseIndex, context);
                                            },
                                            splashColor: Colors.pink[50],
                                            child: Icon(
                                              Icons.volume_up,
                                              color: Colors.red[200],
                                            ),
                                          ),
                                          InkWell(
                                            customBorder:
                                                RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            onTap: () {
                                              Clipboard.setData(ClipboardData(
                                                  text: widget
                                                      .translationControl
                                                      .getItem(reverseIndex)
                                                      .translatedText));
                                              Fluttertoast.showToast(
                                                  msg:
                                                      'TRANS_COPY_MESSAGE'.tr(),
                                                  toastLength:
                                                      Toast.LENGTH_SHORT,
                                                  gravity: ToastGravity.BOTTOM,
                                                  timeInSecForIosWeb: 1,
                                                  backgroundColor:
                                                      const Color.fromARGB(
                                                          255, 104, 103, 103),
                                                  textColor: Colors.white,
                                                  fontSize: 16.0);
                                            },
                                            splashColor: Colors.pink[50],
                                            child: Icon(
                                              Icons.copy,
                                              color: Colors.red[200],
                                            ),
                                          ),
                                          InkWell(
                                            customBorder:
                                                RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            onTap: () {
                                              setState(() {
                                                widget.translationControl
                                                    .togglestarIcon(
                                                        reverseIndex,
                                                        existInStarred: widget
                                                            .translationControl
                                                            .isRecordStarred(widget
                                                                .translationControl
                                                                .getItem(
                                                                    reverseIndex)
                                                                .input));
                                              });
                                            },
                                            child: Icon(
                                              widget.translationControl
                                                      .isRecordStarred(widget
                                                          .translationControl
                                                          .getItem(reverseIndex)
                                                          .input)
                                                  ? Icons.grade_sharp
                                                  : Icons.grade_outlined,
                                              color: Colors.red[200],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading) ...[
            Opacity(
              opacity: 0.5,
              child: Container(
                width: double.infinity,
                height: contextHeight,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(0.0),
                  color: Colors.black, // Black overlay
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.4 - 25,
              left: MediaQuery.of(context).size.width * 0.5 - 25,
              child: Align(
                alignment: Alignment.center,
                child: SizedBox(
                  width: contextHeight * 0.05,
                  height: contextHeight * 0.05,
                  child: SpinKitSquareCircle(
                    color: Colors.red[300],
                    size: 50.0,
                  ),
                ),
              ),
            ),
          ],
        ]),
      ),
    );
  }

  List<PopupMenuEntry<String>> _buildLanguageSet() {
    return [
      PopupMenuItem<String>(
        value: "id",
        child: Text(
          "TRANS_LANGUAGE_IDN".tr(),
        ),
      ),
      PopupMenuItem<String>(
        value: "en",
        child: Text(
          "TRANS_LANGUAGE_EN".tr(),
        ),
      ),
      PopupMenuItem<String>(
        value: "zh",
        child: Text(
          "TRANS_LANGUAGE_ZH".tr(),
        ),
      ),
      PopupMenuItem<String>(
        value: "tai",
        child: Text(
          "TRANS_LANGUAGE_TAI".tr(),
        ),
      ),
    ];
  }

  refresh() {
    setState(() {});
  }
}
