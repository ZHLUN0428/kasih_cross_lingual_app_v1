import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:http/http.dart' as http;
import 'package:kasih_cross_lingual_app/functions/toast.dart';
import 'package:toastification/toastification.dart';
import 'dart:convert';

import '../controls/control_page_and_auth.dart';
import '../controls/control_audio_transHistory.dart';
import 'translate_history_page.dart';
import 'mi2sApis/socket_tts.dart';
import 'mi2sApis/translate.dart';
import 'package:fluttertoast/fluttertoast.dart';

//initial dropdown_menu content, left right list are both the same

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

  // Define the languageListMap here, at the top, so that it’s accessible in all methods
  Map<String, String> languageListMap = {
    "id": 'TRANS_LANGUAGE_IDN'.tr(),
    "zh": 'TRANS_LANGUAGE_ZH'.tr(),
    "tai": 'TRANS_LANGUAGE_TAI'.tr(),
    "en": 'TRANS_LANGUAGE_EN'.tr(),
  };

  @override
  void initState() {
    super.initState();
    fromLanguage = widget.audioControl.getFromLanguage();
    toLanguage = widget.audioControl.getToLanguage();
  }

  // Translation function
  Future<dynamic> translatefun(String input) async {
    if (input.isEmpty) {
      showCustomToast(
          context: context,
          title: '',
          body: 'TRANS_EMPTY_INPUT'.tr(),
          type: ToastificationType.warning,
          alignment: Alignment.bottomCenter,
          icon: const Icon(Icons.warning, color: Colors.white),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.red[400]);
      return;
    }
    setState(() {
      _isLoading = true;
    });
    String? tempTranslated;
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
        widget.translationControl.setCurrentTranslation(tempTranslated);
        refresh();
        String tempTaibun = tempTranslated;
        String temp=tempTranslated;
        if (fromLanguage == "zh" && toLanguage == "tai") {
          try {
            tempTaibun =
                await translate(tempTaibun, "taibun", "tailou", context);
            tempTranslated=tempTaibun;
          } catch (error) {
            debugPrint("taibun2tailou error");
          }
        }
        tempTranslated=tempTaibun;
        String audioPath = 'None';
        try {
          Text2Speech tts = Text2Speech();
          audioPath = await tts.connect(tempTranslated, toLanguage, context);
        } catch (error) {
          debugPrint("socket unreachable");
          audioPath = 'None';
        }
        tempTranslated=temp;
        TranslationRecord translationRecord = TranslationRecord(
            input: input,
            translatedText: tempTranslated,
            targetLanguage: toLanguage,
            audioPath: audioPath);

        widget.translationControl.append(translationRecord);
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

  void _showReportErrorDialog(BuildContext context) {
    TextEditingController correctTranslationController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('REPORT_ERROR_TITLE'.tr()),  // Use localization for title
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('REPORT_INPUT_LANGUAGE'.tr() + ': ${languageListMap[fromLanguage]}'), // Localized text
                Text('REPORT_TARGET_LANGUAGE'.tr() + ': ${languageListMap[toLanguage]}'),  // Localized text
                Text('REPORT_ORIGINAL_TEXT'.tr() + ': ${textTranslateTextController.text}'),  // Localized text
                Text('REPORT_WRONG_TRANSLATION'.tr() + ': $bottomTranslatedText'),  // Localized text
                TextField(
                  controller: correctTranslationController,
                  decoration: InputDecoration(
                    labelText: 'REPORT_CORRECT_TRANSLATION'.tr(),  // Localized text
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();  // Close dialog without saving
              },
              child: Text('CANCEL'.tr()),  // Localized cancel button
            ),
            TextButton(
              onPressed: () {
                String correctTranslation = correctTranslationController.text;

                // Define the model based on the input and target languages
                String model = determineModel(fromLanguage, toLanguage);

                _saveErrorReportToServer(
                  inputLanguage: fromLanguage,
                  targetLanguage: toLanguage,
                  originalText: textTranslateTextController.text,
                  wrongTranslation: bottomTranslatedText,
                  correctTranslation: correctTranslation,
                  model: model,
                );

                Navigator.of(context).pop();  // Close dialog after saving
                _showThankYouDialog(context);  // Show thank you message
              },
              child: Text('SUBMIT'.tr()),  // Localized submit button
            ),
          ],
        );
      },
    );
  }

  void _showThankYouDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('THANK_YOU_TITLE'.tr()), // Use localization for title
          content: Text('THANK_YOU_MESSAGE'.tr()), // Use localization for message
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
              },
              child: Text('OK'.tr()), // Use localization for the "OK" button
            ),
          ],
        );
      },
    );
  }


  // Save error report locally or send to the server
  void _saveErrorReportToServer({
    required String inputLanguage,
    required String targetLanguage,
    required String originalText,
    required String wrongTranslation,
    required String correctTranslation,
    required String model,
  }) async {
    // Prepare the data to send
    Map<String, dynamic> errorReport = {
      'input_language': inputLanguage,
      'target_language': targetLanguage,
      'original_text': originalText,
      'wrong_translation': wrongTranslation,
      'correct_translation': correctTranslation,
      'model': model,
    };

    // Print the data before sending
    print('Prepared data to send: $errorReport');
    final url = Uri.parse('http://140.116.245.149:8865/submit_correction');
    try {
      print('Attempting to establish connection to server...');
      final response = await http
          .post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(errorReport),
      )
          .timeout(
        const Duration(seconds: 4),
        onTimeout: () {
          print('Request timed out after 4 seconds');
          Fluttertoast.showToast(
            msg: "CORRECTION_TIMEOUT".tr(),
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.orange,
            textColor: Colors.white,
            fontSize: 16.0,
          );
          return http.Response('Request Timeout', 408);
        },
      );

      if (response.statusCode == 200) {
        print('Correction successfully submitted.');
        Fluttertoast.showToast(
          msg: "CORRECTION_SUCCESS".tr(),
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      } else {
        print('Failed to submit correction: ${response.body}');
        Fluttertoast.showToast(
          msg: "CORRECTION_FAILED".tr(),
          toastLength: Toast.LENGTH_SHORT,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
    } catch (error) {
      print('Connection failed: $error');
      Fluttertoast.showToast(
        msg: "CORRECTION_ERROR".tr(),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
  }


  String determineModel(String inputLanguage, String targetLanguage) {
    if (inputLanguage == "zh") {
      if (targetLanguage == "en") {
        return 'zh2en_0406Osborn';
      } else if (targetLanguage == "id") {
        return 'zh2id_kevin';
      } else if (targetLanguage == "tai") {
        return 'zh2tai';
      } else if (targetLanguage == "hakka") {
        return 'zh2hakka';
      }
    } else if (inputLanguage == "en") {
      if (targetLanguage == "zh") {
        return 'en2zh_0416Osborn';
      } else if (targetLanguage == "id") {
        return 'en2id';
      } else if (targetLanguage == "tai") {
        return 'en2tai';
      } else if (targetLanguage == "hakka") {
        return 'en2hakka';
      }
    } else if (inputLanguage == "id") {
      if (targetLanguage == "zh") {
        return 'id2zh_kevin';
      } else if (targetLanguage == "tai") {
        return 'id2tai';
      } else if (targetLanguage == "en") {
        return 'id2en';
      } else if (targetLanguage == "hakka") {
        return 'id2hakka';
      }
    } else if (inputLanguage == "tai") {
      if (targetLanguage == "zh") {
        return 'tai2zh';
      } else if (targetLanguage == "id") {
        return "tai2id";
      } else if (targetLanguage == "en") {
        return 'tai2en';
      } else if (targetLanguage == "hakka") {
        return 'tai2hakka';
      }
    } else if (inputLanguage == "hakka") {
      if (targetLanguage == "zh") {
        return 'hakka2zh';
      } else if (targetLanguage == "id") {
        return "hakka2id";
      } else if (targetLanguage == "en") {
        return 'hakka2en';
      } else if (targetLanguage == "tai") {
        return 'hakka2tai';
      }
    }
    return 'default_model'; // Return a default model if no match
  }

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);

    bottomTranslatedText = widget.translationControl.getCurrentTranslation();
    textTranslateTextController.text =
        widget.translationControl.getCurrentInput();

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () async {
        if (MediaQuery.of(context).viewInsets.bottom != 0) {
          FocusManager.instance.primaryFocus?.unfocus();
          if (textTranslateTextController.text.isNotEmpty) {
            await translatefun(textTranslateTextController.text).then((value) {
              bottomTranslatedText = value.toString();
            });
          }
        }
      },
      child: SingleChildScrollView(
        child: Stack(
          children: [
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
                      height: 50,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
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
                                  children: [
                                    Text(
                                      languageListMap[widget.audioControl
                                          .getFromLanguage()]!,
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
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.0),
                            child: IconButton(
                              icon: Icon(
                                Icons.compare_arrows_sharp,
                                color: Colors.red[200],
                                size: 28,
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
                          Expanded(
                            child: Center(
                              child: PopupMenuButton<String>(
                                onSelected: (String value) {
                                  setState(() {
                                    toLanguage = value;
                                    widget.audioControl
                                        .setToLanguage(toLanguage);
                                  });
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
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
                      color: Colors
                          .grey[300], // Ensure grey background is applied here
                    ),
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16.0, vertical: 8.0),
                              child: Text(
                                languageListMap[
                                    widget.audioControl.getFromLanguage()]!,
                                style: TextStyle(
                                    fontSize: 16 / textScale,
                                    color: Colors.red),
                              ),
                            ),
                            SizedBox(
                              height: contextHeight * 0.07,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                child: TextField(
                                  keyboardType: TextInputType.multiline,
                                  minLines: 1,
                                  controller: textTranslateTextController,
                                  decoration: InputDecoration(
                                    hintText: 'TRANS_TXTINPUT'.tr(),
                                    border: InputBorder.none,
                                    contentPadding:
                                        const EdgeInsets.only(left: 15.0),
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
                                    fontSize: 16 / textScale,
                                    color: Colors.red),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.only(left: 15.0),
                              height: contextHeight * 0.07,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                child: Text(bottomTranslatedText),
                              ),
                            ),
                          ],
                        ),
                        Positioned(
                          bottom: 10,
                          right: 10,
                          child: IconButton(
                            icon: Icon(Icons.flag, color: Colors.red),
                            onPressed: () {
                              _showReportErrorDialog(
                                  context); // Open report dialog
                            },
                          ),
                        ),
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
                          left: contextWidth * 0.03,
                          right: contextWidth * 0.03),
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
                                                widget.translationControl.play(
                                                    reverseIndex, context);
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
                                                    msg: 'TRANS_COPY_MESSAGE'
                                                        .tr(),
                                                    toastLength:
                                                        Toast.LENGTH_SHORT,
                                                    gravity:
                                                        ToastGravity.BOTTOM,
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
                                                  widget.translationControl.togglestarIcon(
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
                                                            .getItem(
                                                                reverseIndex)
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
                    color: Colors.black,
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
          ],
        ),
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
