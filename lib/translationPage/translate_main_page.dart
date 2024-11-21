import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:kasih_cross_lingual_app/translationPage/components/button_container.dart';
import 'package:kasih_cross_lingual_app/translationPage/components/language_selector.dart';
import 'package:kasih_cross_lingual_app/translationPage/components/translation_container.dart';
import 'package:kasih_cross_lingual_app/translationPage/translate_error_report.dart';
import 'package:kasih_cross_lingual_app/translationPage/translate_favorite.dart';
import '../controls/control_page_and_auth.dart';
import '../controls/control_audio_transHistory.dart';
import 'translate_history_page.dart';
import 'mi2sApis/socket_tts.dart';
import 'mi2sApis/translate.dart';
import 'package:fluttertoast/fluttertoast.dart';

class TranslateMainPage extends StatefulWidget {
  final IndexControl currentPage;
  final AudioPlayRecordController audioControl;
  final TranslationRecordControl translationControl;

  const TranslateMainPage({
    super.key,
    required this.currentPage,
    required this.audioControl,
    required this.translationControl,
  });

  @override
  State<TranslateMainPage> createState() => _TranslateMainPageState();
}

class _TranslateMainPageState extends State<TranslateMainPage> {
  final textTranslateTextController = TextEditingController();
  Future<String?>? translatedtext;
  FocusNode focusnode = FocusNode();
  String bottomTranslatedText = "";
  String upperInputText = "";
  List<String> userinputlist = [];
  bool _isLoading = false;
  String fromLanguage = "id";
  String toLanguage = "tai";
  int recordNumber = 0;
  void refresh() {
    setState(() {});
  }

  late AudioPlayRecordController audioController;

  // Define the languageListMap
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
    audioController = AudioPlayRecordController(refresh);
  }

  // Method to filter out the selected language on the opposite side
  List<String> _getAvailableLanguages(String excludeLanguage) {
    return languageListMap.keys
        .where((lang) => lang != excludeLanguage)
        .toList(); // Exclude the opposite language
  }

  // Translation function
  Future<dynamic> translatefun(
    String input,
  ) async {
    fromLanguage = widget.audioControl.getFromLanguage();
    toLanguage = widget.audioControl.getToLanguage();
    if (input.isEmpty) {
      Fluttertoast.showToast(
        msg: 'TRANS_EMPTY_INPUT'.tr(),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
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
        if (tempTranslated.isEmpty) {
          return;
        }
        refresh();
        String tempTaibun = tempTranslated;
        String temp = tempTranslated;
        if (toLanguage == "tai") {
          try {
            tempTaibun =
                await translate(tempTaibun, "taibun", "tailou", context);
            tempTranslated = tempTaibun;
          } catch (error) {
            debugPrint("taibun2tailou error");
          }
        }
        tempTranslated = tempTaibun;
        String audioPath = 'None';
        try {
          Text2Speech tts = Text2Speech();
          audioPath = await tts.connect(tempTranslated, toLanguage, context);
        } catch (error) {
          debugPrint("socket unreachable");
          audioPath = 'None';
        }
        tempTranslated = temp;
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

  // Use the TranslationErrorReport to show report dialog
  void _showReportErrorDialog(BuildContext context) {
    // Check if both the original text and translation exist
    if (textTranslateTextController.text.isEmpty ||
        bottomTranslatedText.isEmpty) {
      // Show a warning using Fluttertoast if either field is empty
      Fluttertoast.showToast(
        msg: 'TRANS_EMPTY_INPUT'.tr(), // Localized message
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return; // Don't show the dialog if validation fails
    }

    // Proceed to show the error report dialog if both fields are valid
    TranslationErrorReport.showReportErrorDialog(
      context: context,
      fromLanguage: fromLanguage,
      toLanguage: toLanguage,
      originalText: textTranslateTextController.text,
      wrongTranslation: bottomTranslatedText,
      languageListMap: languageListMap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);

    bottomTranslatedText = widget.translationControl.getCurrentTranslation();
    textTranslateTextController.text =
        widget.translationControl.getCurrentInput();

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.only(
                top: contextHeight * 0.02,
                left: contextWidth * 0.05,
                right: contextWidth * 0.05,
                bottom: 0),
            child: Column(
              children: <Widget>[
                TranslationContainer(
                  translationControl: widget.translationControl,
                  contextHeight: contextHeight,
                  textScale: textScale,
                  languageListMap: languageListMap,
                  upperInputText: widget.translationControl.getCurrentInput(),
                  bottomTranslatedText: bottomTranslatedText,
                  fromLanguage: widget.audioControl.getFromLanguage(),
                  toLanguage: widget.audioControl.getToLanguage(),
                  onSubmitted: (string) async {
                    if (MediaQuery.of(context).viewInsets.bottom != 0) {
                      FocusManager.instance.primaryFocus?.unfocus();
                      if (string.isNotEmpty) {
                        await translatefun(string).then((value) {
                          bottomTranslatedText = value.toString();
                        });
                      }
                    }
                  },
                  onClear: () {
                    setState(() {
                      widget.translationControl.setCurrentTranslation("");
                    });
                  },
                  showReportErrorDialog: _showReportErrorDialog,
                ),
                SizedBox(
                  height: contextHeight * 0.02,
                ),
                LanguageSelector(
                  languageListMap: languageListMap,
                  fromLanguage: widget.audioControl.getFromLanguage(),
                  toLanguage: widget.audioControl.getToLanguage(),
                  onFromLanguageChanged: (String newLanguage) {
                    setState(() {
                      widget.audioControl.setfromLanguage(newLanguage);
                    });
                  },
                  onToLanguageChanged: (String newLanguage) {
                    setState(() {
                      widget.audioControl.setToLanguage(newLanguage);
                    });
                  },
                  onSwapLanguages: () {
                    setState(() {
                      widget.audioControl.swapLanguage();
                    });
                  },
                ),
                ButtonContainer(
                  onLeftButtonPressed: () => {
                    Navigator.of(context)
                        .push(
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) {
                              return FavoritePage(
                                translationControl: widget.translationControl,
                              );
                            },
                            transitionsBuilder: (context, animation,
                                secondaryAnimation, child) {
                              const begin = 0.0;
                              const end = 1.0;
                              const curve = Curves.easeInOut;

                              var tween = Tween(begin: begin, end: end)
                                  .chain(CurveTween(curve: curve));

                              return FadeTransition(
                                opacity: animation.drive(tween),
                                child: child,
                              );
                            },
                            transitionDuration:
                                const Duration(milliseconds: 150),
                          ),
                        )
                        .then((value) => setState(() {}))
                  },
                  onRightButtonPressed: () {
                    Widget itemHolder = TranslateHistoryPage(
                      translationControl: widget.translationControl,
                      currentPage: widget.currentPage,
                    );

                    widget.currentPage.pagePush(context.widget, itemHolder);
                  },
                  leftIcon: Icons.star,
                  middleIcon: Icons.mic_rounded,
                  rightIcon: Icons.history,
                  translationControl: widget.translationControl,
                  audioController: widget.audioControl,
                  recordNumber: recordNumber,
                  isLoading: _isLoading,
                  refresh: () {
                    setState(() {});
                  },
                )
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
    );
  }

  List<PopupMenuEntry<String>> _buildLanguageSet(
      {required String excludeLanguage}) {
    return _getAvailableLanguages(excludeLanguage)
        .map(
          (lang) => PopupMenuItem<String>(
            value: lang,
            child: Text(
              languageListMap[lang]!,
            ),
          ),
        )
        .toList();
  }
}
