import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/main.dart';
import 'package:kasih_cross_lingual_app/translationPage/components/language_selector.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:kasih_cross_lingual_app/translationPage/components/button_container.dart';
import 'package:kasih_cross_lingual_app/translationPage/components/translation_container.dart';
import 'package:kasih_cross_lingual_app/translationPage/translate_error_report.dart';
import 'package:kasih_cross_lingual_app/translationPage/translate_favorite.dart';
import '../controls/control_page_and_auth.dart';
import '../controls/control_audio_transHistory.dart';
import 'translate_history_page.dart';
import 'mi2sApis/socket_tts.dart';
import 'mi2sApis/translate.dart';

class TranslateMainPage extends StatefulWidget {
  final IndexControl currentPage;
  final AudioPlayRecordController audioControl;
  final TranslationRecordControl translationControl;
  static bool _hasCheckedWelcomeOnResume = false;
  static bool hasShownWelcomeThisLaunch = false;

  const TranslateMainPage({
    Key? key,
    required this.currentPage,
    required this.audioControl,
    required this.translationControl,
  }) : super(key: key);

  @override
  State<TranslateMainPage> createState() => _TranslateMainPageState();
}

class _TranslateMainPageState extends State<TranslateMainPage> with WidgetsBindingObserver {
  late TutorialState tutorialState;
  BuildContext? myContext;

  // GlobalKeys for tutorial steps
  final GlobalKey _translationContainerKey = GlobalKey();
  final GlobalKey _fromLanguageDropdownKey = GlobalKey();
  final GlobalKey _toLanguageDropdownKey = GlobalKey();
  final GlobalKey _swapButtonKey = GlobalKey();
  final GlobalKey _leftButtonKey = GlobalKey();
  final GlobalKey _middleButtonKey = GlobalKey();
  final GlobalKey _rightButtonKey = GlobalKey();

  final textTranslateTextController = TextEditingController();
  FocusNode focusnode = FocusNode();
  String bottomTranslatedText = "";
  bool _isLoading = false;
  String fromLanguage = "id";
  String toLanguage = "tai";
  int recordNumber = 0;

  late AudioPlayRecordController audioController;

  // Define the languageListMap
  Map<String, String> languageListMap = {
    "id": 'TRANS_LANGUAGE_IDN'.tr(),
    "zh": 'TRANS_LANGUAGE_ZH'.tr(),
    "tai": 'TRANS_LANGUAGE_TAI'.tr(),
    "en": 'TRANS_LANGUAGE_EN'.tr(),
    "hakka":'TRANS_LANGUAGE_HAK'.tr(),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAndShowTutorial();
    fromLanguage = widget.audioControl.getFromLanguage();
    toLanguage = widget.audioControl.getToLanguage();
    audioController = AudioPlayRecordController(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // 🔁 Important
    textTranslateTextController.dispose();
    focusnode.dispose();
    tutorialState.removeListener(_tutorialListener);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    tutorialState = Provider.of<TutorialState>(context, listen: false);
    tutorialState.addListener(_tutorialListener);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed && !TranslateMainPage._hasCheckedWelcomeOnResume) {
      TranslateMainPage._hasCheckedWelcomeOnResume = true;

      // Reset the "hasShownWelcomeThisLaunch" flag
      TranslateMainPage.hasShownWelcomeThisLaunch = false;

      debugPrint("🔄 App resumed. Resetting welcome dialog flag.");

      if (mounted) {
        _checkAndShowTutorial(); // Optionally re-check
      }
    }
  }

  void _tutorialListener() {
    if (tutorialState.startTutorial) {
      _startTutorial();
      tutorialState.resetTutorial();
    }
  }

  void _startTutorial() {
    if (myContext != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => ShowCaseWidget.of(myContext!).startShowCase([
          _translationContainerKey,
          _fromLanguageDropdownKey,
          _swapButtonKey,
          _toLanguageDropdownKey,
          _leftButtonKey,
          _middleButtonKey,
          _rightButtonKey,
        ]),
      );
    }
  }

  // Translation function
  Future<dynamic> translatefun(String input) async {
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
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }
    String? tempTranslated;
    widget.translationControl.setCurrentInput(input);

    if (fromLanguage == toLanguage) {
      tempTranslated = "";
    } else {
      try {
        
        tempTranslated =
            await translate(input, fromLanguage, toLanguage, context);
        widget.translationControl.setCurrentTranslation(tempTranslated);
        if (tempTranslated.isEmpty) {
          return;
        }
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
      } on Exception catch (e) {
        debugPrint(e.toString());
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
        return tempTranslated;
      }
    }
  }

  // Show report error dialog
  void _showReportErrorDialog(BuildContext context) {
    if (textTranslateTextController.text.isEmpty ||
        bottomTranslatedText.isEmpty) {
      Fluttertoast.showToast(
        msg: 'TRANS_EMPTY_INPUT'.tr(),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }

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
    final double textScale = MediaQuery.of(context).textScaleFactor;

    bottomTranslatedText = widget.translationControl.getCurrentTranslation();
    textTranslateTextController.text =
        widget.translationControl.getCurrentInput();

    return ShowCaseWidget(
      builder: Builder(
        builder: (context) {
          myContext = context;
          return Stack(
            children: [
              SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Container(
                  margin: EdgeInsets.only(
                    top: contextHeight * 0.02,
                    left: contextWidth * 0.05,
                    right: contextWidth * 0.05,
                    bottom: 0,
                  ),
                  child: Column(
                    children: <Widget>[
                      Showcase(
                        key: _translationContainerKey,
                        description: "TRANS_TUTORIAL_TRANSLATE_CONTAINER".tr(),
                        child: TranslationContainer(
                          translationControl: widget.translationControl,
                          textScale: textScale,
                          languageListMap: languageListMap,
                          upperInputText:
                              widget.translationControl.getCurrentInput(),
                          bottomTranslatedText: bottomTranslatedText,
                          fromLanguage: fromLanguage,
                          toLanguage: toLanguage,
                          onSubmitted: (string) async {
                            if (MediaQuery.of(context).viewInsets.bottom != 0) {
                              FocusManager.instance.primaryFocus?.unfocus();
                              if (string.isNotEmpty) {
                                await translatefun(string);
                              }
                            }
                          },
                          onClear: () {
                            if (mounted) {
                              setState(() {
                                widget.translationControl
                                    .setCurrentTranslation("");
                              });
                            }
                          },
                          showReportErrorDialog: _showReportErrorDialog,
                        ),
                      ),
                      SizedBox(
                        height: contextHeight * 0.02,
                      ),
                      LanguageSelector(
                        languageListMap: languageListMap,
                        fromLanguage: fromLanguage,
                        toLanguage: toLanguage,
                        onFromLanguageChanged: (String newLanguage) {
                          if (mounted) {
                            setState(() {
                              fromLanguage = newLanguage;
                              widget.audioControl.setfromLanguage(newLanguage);
                            });
                          }
                        },
                        onToLanguageChanged: (String newLanguage) {
                          if (mounted) {
                            setState(() {
                              toLanguage = newLanguage;
                              widget.audioControl.setToLanguage(newLanguage);
                            });
                          }
                        },
                        onSwapLanguages: () {
                          if (mounted) {
                            setState(() {
                              widget.audioControl.swapLanguage();
                              String temp = fromLanguage;
                              fromLanguage = toLanguage;
                              toLanguage = temp;
                            });
                          }
                        },
                        fromLanguageKey: _fromLanguageDropdownKey,
                        toLanguageKey: _toLanguageDropdownKey,
                        swapButtonKey: _swapButtonKey,
                      ),
                      SizedBox(
                        height: contextHeight * 0.02,
                      ),
                      ButtonContainer(
                        onLeftButtonPressed: () => {
                          Navigator.of(context)
                              .push(
                                PageRouteBuilder(
                                  pageBuilder:
                                      (context, animation, secondaryAnimation) {
                                    return FavoritePage(
                                      translationControl:
                                          widget.translationControl,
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

                          widget.currentPage
                              .pagePush(context.widget, itemHolder);
                        },
                        leftIcon: Icons.star,
                        middleIcon: Icons.mic_rounded,
                        rightIcon: Icons.history,
                        translationControl: widget.translationControl,
                        audioController: widget.audioControl,
                        recordNumber: recordNumber,
                        refresh: () {
                          if (mounted) {
                            setState(() {});
                          }
                        },
                        leftButtonKey: _leftButtonKey,
                        middleButtonKey: _middleButtonKey,
                        rightButtonKey: _rightButtonKey,
                        onLoadingStateChanged: (bool newState) {
                          setState(() {
                            _isLoading = newState;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              // Loading Overlay
              if (_isLoading)
                Opacity(
                  opacity: 0.5,
                  child: Container(
                    width: double.infinity,
                    height: contextHeight,
                    color: Colors.black,
                  ),
                ),
              // Loading Spinner
              if (_isLoading)
                Center(
                  child: SizedBox(
                    width: contextHeight * 0.05,
                    height: contextHeight * 0.05,
                    child: SpinKitSquareCircle(
                      color: Colors.red[300],
                      size: 50.0,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // Tutorial Checker
  Future<void> _checkAndShowTutorial() async {
    debugPrint("🚀 _checkAndShowTutorial called");

    // ✅ Only show if it hasn't been shown yet this app launch
    if (!TranslateMainPage.hasShownWelcomeThisLaunch) {
      TranslateMainPage.hasShownWelcomeThisLaunch = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        debugPrint("💬 Showing welcome dialog");
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Kasih App'),
            content: Text('TRANS_WELCOME_MESSAGE'.tr()),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('TRANS_OK'.tr()),
              ),
            ],
          ),
        );
      });
    } else {
      debugPrint("🔁 Welcome already shown this launch");
    }

    // Tutorial logic still OK to run once (optional)
    final prefs = await SharedPreferences.getInstance();
    final hasShownTutorial = prefs.getBool('hasShownTranslateTutorial') ?? false;
    if (!hasShownTutorial && mounted) {
      _startTutorial();
      await prefs.setBool('hasShownTranslateTutorial', true);
    }
  }

}
