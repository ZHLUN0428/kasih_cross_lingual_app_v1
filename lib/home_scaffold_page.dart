import 'dart:convert';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/download_page.dart';
import 'package:kasih_cross_lingual_app/functions/card_tutorial.dart';
import 'package:kasih_cross_lingual_app/main.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/live_learn_area.dart';
import 'package:kasih_cross_lingual_app/resourcePage/resource_main_page.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/search_page.dart';
import 'package:kasih_cross_lingual_app/translationPage/translate_favorite.dart';
import 'package:kasih_cross_lingual_app/translationPage/translate_main_page.dart';
import 'package:kasih_cross_lingual_app/update_assets_service.dart';
import 'package:provider/provider.dart';
import 'controls/control_audio_transHistory.dart';
import 'controls/control_page_and_auth.dart';
import 'homePage/home_page.dart'; // 主目錄
import 'setConfig/set_config_page.dart'; // 個人化設定
import 'package:record/record.dart';
import 'package:kasih_cross_lingual_app/rating_dialog.dart';
import 'package:vibration/vibration.dart';
import 'package:path_provider/path_provider.dart';

// 以下為 home page 的骨幹，設計好的頁面都在以下新增
// 盡量不要動到 config
class HomePageScaffold extends StatefulWidget {
  const HomePageScaffold({
    super.key,
  });

  @override
  State<HomePageScaffold> createState() => _HomePageScaffoldState();
}

class _HomePageScaffoldState extends State<HomePageScaffold>
    with TickerProviderStateMixin {
  // 錄音參數
  int recordNumber = 0;
  bool isRecord = false; //當前是否正在錄音
  late AudioPlayRecordController audioController;
  final TranslationRecordControl translationControl =
      TranslationRecordControl();
  AudioEncoder encoder = AudioEncoder.wav;
  final audioPlayer = AudioPlayer();
  // NOTE all variable
  late IndexControl currentPage;
  late Widget _body;
  // floating action button 設定，為了讓他不要動，所以寫在最外面，這樣一來就不會切換頁面而使 build 重新啟動
  final FloatingActionButtonLocation fabLocation = FloatingButtonCustomLocation(
    FloatingActionButtonLocation.centerDocked,
    offsetX: 0,
    offsetY: 0,
  );

  // 動畫
  bool _isLongPressed = false;

  // Asset update status
  bool assetsIsUpToDate = true; // Set to false to trigger the dialog

  // 基本目錄都在這邊做設定
  List<Widget> _buildScreen() {
    return [
      HomePage(
        // 主頁
        currentPage: currentPage,
      ),
      TranslateMainPage(
        currentPage: currentPage,
        audioControl: audioController,
        translationControl: translationControl,
      ),
      ResourcePage(
        currentPage: currentPage,
      ),
      SetConfigPage(
        // 設定葉面
        currentPage: currentPage,
      ),
    ];
  }

  // 底下 appbar 的參數都在這邊設定
  List<Widget> _buildBottomAppbar() {
    return [
      // Add Padding to the Home button to push it left
      Padding(
        padding: const EdgeInsets.only(left: 0.0), // This moves the button left
        child: NavigationDestination(
          icon: const Icon(Icons.home_filled),
          label: "MAIN_BOTTOMBAR_HOME_BTN".tr(),
        ),
      ),
      // Add Padding to the Translate button to push it right
      Padding(
        padding:
            const EdgeInsets.only(right: 32.0), // This moves the button right
        child: NavigationDestination(
          icon: const Icon(Icons.translate),
          label: "MAIN_BOTTOMBAR_TRANSLATE_BTN".tr(),
        ),
      ),
      // Add Padding to the Resource button to push it left
      Padding(
        padding:
            const EdgeInsets.only(left: 32.0), // This moves the button left
        child: NavigationDestination(
          icon: const Icon(Icons.difference),
          label: "MAIN_BOTTOMBAR_RESOURCE_BTN".tr(),
        ),
      ),
      // Add Padding to the Settings button to push it right
      Padding(
        padding:
            const EdgeInsets.only(right: 0.0), // This moves the button right
        child: NavigationDestination(
          icon: const Icon(Icons.settings),
          label: "MAIN_BOTTOMBAR_ACCOUNT_BTN".tr(),
        ),
      ),
    ];
  }

  @override
  void initState() {
    super.initState();

    if (Platform.isIOS) {
      encoder = AudioEncoder.pcm16bit;
    } else {
      encoder = AudioEncoder.wav;
    }
    currentPage = IndexControl(0, refresh, false, context);
    audioController = AudioPlayRecordController(refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showRatingDialogIfNeeded(context); // Existing code for rating dialog

      // Call the async function to check and update assets
      _checkAndUpdateAssets(context);
    });
  }

  Future<void> _checkAndUpdateAssets(BuildContext context) async {
    final updateAssetsService =
        Provider.of<UpdateAssetsService>(context, listen: false);
    try {
      await updateAssetsService.compareMetadata();
      await updateAssetsService.loadClientMetadataVersion();
    } catch (e) {
      print('An error occurred during asset check: $e');
    }
  }

  Future<void> _showRatingDialogIfNeeded(BuildContext context) async {
    await RatingDialog.checkAndShowSurvey(context);
  }

  String formatBytes(int bytes) {
    const int kilo = 1024;
    const int mega = kilo * 1024;
    const int giga = mega * 1024;

    if (bytes >= giga) {
      return '${(bytes / giga).toStringAsFixed(2)} GB';
    } else if (bytes >= mega) {
      return '${(bytes / mega).toStringAsFixed(2)} MB';
    } else if (bytes >= kilo) {
      return '${(bytes / kilo).toStringAsFixed(2)} KB';
    } else {
      return '$bytes Bytes';
    }
  }

  // Implement the download dialog

  void goToFavorite(translationHistory) {}
  PreferredSizeWidget buildAppBar({
    required BuildContext context,
    required double appbarHeight,
    required double contextHeight,
    required double contextWidth,
    required IndexControl currentPage,
  }) {
    return AppBar(
      backgroundColor: Colors.red,
      toolbarHeight: appbarHeight,
      flexibleSpace: Container(
        margin: EdgeInsets.only(top: contextHeight * 0.02),
        child: Row(
          children: [
            Expanded(
              child: Container(
                alignment: Alignment.centerLeft,
                margin: const EdgeInsets.only(left: 10),
                child: currentPage.isBackward
                    ? IconButton(
                        onPressed: () {
                          currentPage.pagePop();
                        },
                        icon: const Icon(
                          Icons.arrow_back_sharp,
                          color: Colors.white,
                        ),
                      )
                    : const SizedBox(),
              ),
            ),
            Container(
              alignment: Alignment.center,
              child: const Image(
                image: AssetImage("assets/backgrounds/Home_KasihLogo.png"),
              ),
            ),
            Expanded(
              child: (currentPage.getCurrentPage() == 1 ||
                      currentPage.getCurrentPage() == 2)
                  ? Container(
                      alignment: Alignment.centerRight,
                      margin: EdgeInsets.only(right: contextHeight * 0.02),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Consumer2<inCardState, UpdateAssetsService>(
                            builder: (context, cardState, assetService, child) {
                              return cardState.isInCardsLayout &&
                                      assetService.assetsIsUpToDate.value
                                  ? IconButton(
                                      icon: Icon(
                                        Icons.info,
                                        size: contextWidth * 0.07,
                                        color: Colors.white,
                                      ),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const TutorialPage(),
                                          ),
                                        );
                                      },
                                    )
                                  : const SizedBox();
                            },
                          ),
                          IconButton(
                            icon: (currentPage.getCurrentPage() == 1
                                ? Icon(
                                    Icons.star,
                                    size: contextWidth * 0.07,
                                    color: Colors.white,
                                  )
                                : const SizedBox.shrink()),
                            onPressed: () {
                              Navigator.of(context)
                                  .push(
                                    PageRouteBuilder(
                                      pageBuilder: (context, animation,
                                          secondaryAnimation) {
                                        return FavoritePage(
                                          translationControl:
                                              translationControl,
                                        );
                                      },
                                      transitionsBuilder: (context, animation,
                                          secondaryAnimation, child) {
                                        const begin = 0.0;
                                        const end = 1.0;
                                        const curve = Curves.easeInOut;

                                        var tween = Tween(
                                                begin: begin, end: end)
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
                                  .then((value) => setState(() {}));
                            },
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget buildSearchAppBar({
    required BuildContext context,
    required double appbarHeight,
    required double contextHeight,
    required double contextWidth,
    required IndexControl currentPage,
  }) {
    final double appbarHeight = contextHeight * 0.08; // 設定上面高度
    final double navbarHeight = contextHeight * 0.1; // 設定底下高度

    return PreferredSize(
      preferredSize: Size.fromHeight(appbarHeight),
      child: AppBar(
        backgroundColor: Colors.red,
        toolbarHeight: appbarHeight,
        flexibleSpace: Container(
          // Centering the search bar within the AppBar by adding vertical padding
          margin: const EdgeInsets.only(left: 10),
          padding: EdgeInsets.only(
            top: (appbarHeight * 0.65), // Centering adjustment
          ),
          child: Row(
            children: [
              // Conditionally display back button if `LiveLearnArea` is in widgetStack

              IconButton(
                onPressed: () {
                  currentPage.pagePop();
                },
                icon: const Icon(
                  Icons.arrow_back_sharp,
                  color: Colors.white,
                ),
              ),
              // Show an empty SizedBox if not present
              // Search bar
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) {
                              return SearchPage(
                                currentPage: currentPage,
                                bottomNavigationBar: NavigationBar(
                                  onDestinationSelected: (int index) {
                                    setState(() {
                                      currentPage.setPage(index);
                                    });
                                    Navigator.of(context).pop();
                                  },
                                  height: navbarHeight,
                                  indicatorColor:
                                      const Color.fromRGBO(239, 190, 190, 1.0),
                                  selectedIndex: currentPage.getCurrentPage(),
                                  destinations: _buildBottomAppbar(),
                                ),
                              );
                            },
                            transitionsBuilder: (context, animation,
                                secondaryAnimation, child) {
                              const begin = 0.0;
                              const end = 1.0;
                              const curve = Curves.easeInOut;

                              var tween = Tween(begin: begin, end: end).chain(
                                CurveTween(curve: curve),
                              );

                              return FadeTransition(
                                opacity: animation.drive(tween),
                                child: child,
                              );
                            },
                            transitionDuration:
                                const Duration(milliseconds: 150),
                          ),
                        )
                        .then((value) => setState(() {}));
                  },
                  child: Container(
                    width: appbarHeight,
                    height: appbarHeight * 0.65,
                    margin: EdgeInsets.only(right: contextWidth * 0.16),
                    padding:
                        EdgeInsets.symmetric(vertical: contextHeight * 0.01),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    child: Row(
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Icon(Icons.search, color: Colors.grey),
                        ),
                        Text(
                          '${"RES_SEARCH_SEARCH".tr()}...',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 錄音使用
    final updateAssetsService =
        Provider.of<UpdateAssetsService>(context, listen: true);
    final record = Record();
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    // ignore: unused_local_variable
    final double textScale = MediaQuery.of(context).textScaleFactor;
    final double appbarHeight = contextHeight * 0.08; // 設定上面高度
    final double navbarHeight = contextHeight * 0.1; // 設定底下高度
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    List<Widget> differentPages = _buildScreen();
    List<Widget> bottomAppbar = _buildBottomAppbar();
    final double floatBtnSize = contextHeight * 0.08;

    final dynamic myFloatingButton = AvatarGlow(
      endRadius: 80.0, // Controls how large the glow effect will be
      glowColor: Colors.red, // Color of the glow
      animate: isRecord, // Enable the animation only when recording
      duration:
          const Duration(milliseconds: 2000), // How fast the glow animates
      repeat: true, // Repeats the glow effect
      child: SizedBox(
        height: floatBtnSize,
        width: floatBtnSize,
        child: FloatingActionButton(
          shape: const CircleBorder(),
          backgroundColor: _isLongPressed ? Colors.white : Colors.red,
          onPressed: () async {
            if (isRecord == false) {
              // 首先設定，為了使按鈕變白
              setState(() {
                isRecord = true;
                _isLongPressed = true;
              });
              // 震動一下 讓你上天，等一下就好了喔寶貝
              await Vibration.hasVibrator().then(
                (value) {
                  if (value == true) {
                    Vibration.vibrate(duration: 10, amplitude: 255);
                  }
                },
              );
              // 開始錄音
              if (await record.hasPermission()) {
                Directory tempDir = await getTemporaryDirectory();
                audioController
                    .setAudioPath('${tempDir.path}/record$recordNumber.wav');
                recordNumber++;
                debugPrint(audioController.getCurrentAudioPath());

                await record.start(
                  numChannels: 1,
                  path: audioController.getCurrentAudioPath(),
                  encoder: encoder,
                  bitRate: 128000,
                  samplingRate: 16000,
                );
                setState(() {
                  isRecord = true;
                });
              }
            } else {
              setState(() {
                isRecord = false;
                _isLongPressed = false;
              });
              // 停止錄音並翻譯
              currentPage.setPage(1);
              await Vibration.hasVibrator().then(
                (value) {
                  if (value == true) {
                    Vibration.vibrate(duration: 10, amplitude: 255);
                  }
                },
              );
              await record.stop();
              var fileBytes = await File(audioController.getCurrentAudioPath())
                  .readAsBytes();
              audioController.setBase64String(base64Encode(fileBytes));
              isRecord = false;

              List<String> value = await audioController
                  .recognitionCurrentString(translationControl, context,
                      screenHeight: screenHeight);

              if (value[0].isEmpty || value[0] == '<{silent}>') {
                return;
              }

              TranslationRecord transLog = TranslationRecord(
                input: value[0],
                translatedText: value[1],
                audioPath: value[2],
                targetLanguage: value[3],
              );
              translationControl.append(transLog);
              sendAnalytic('translate', 'translate_id',
                  "${audioController.origin}2${audioController.trans}");
              refresh();
            }
          },
          child: Icon(
            Icons.mic_rounded,
            color: _isLongPressed ? Colors.red : Colors.white,
            size: 50.0,
          ),
        ),
      ),
    );

    _body = currentPage.isBackward
        ? currentPage.getCurrentWidget()
        : differentPages[currentPage.getCurrentPage()];

    return Stack(children: [
      PopScope(
          canPop: false,
          onPopInvoked: (_) async {
            if (currentPage.canPop()) {
              currentPage.pagePop();
            }
          },
          child: Scaffold(
            appBar: (currentPage.getCurrentPage() == 2 &&
                    ((currentPage.getCurrentWidget() is LiveLearnArea &&
                            currentPage.widgetStack.isNotEmpty) ||
                        currentPage.widgetStack
                            .any((widget) => widget is LiveLearnArea)))
                ? buildSearchAppBar(
                    context: context,
                    appbarHeight: appbarHeight,
                    contextHeight: contextHeight,
                    contextWidth: contextWidth,
                    currentPage: currentPage,
                  )
                : buildAppBar(
                    context: context,
                    appbarHeight: appbarHeight,
                    contextHeight: contextHeight,
                    contextWidth: contextWidth,
                    currentPage: currentPage,
                  ),

            backgroundColor: Colors.white,
            resizeToAvoidBottomInset: false,
            // 不要讓鍵盤擠壓頁面
            // body: differentPages[currentPageIndex > 2 ? currentPageIndex - 1 : currentPageIndex],    // NOTE: 這個就是如果上面被替換要換的 body
            body: _body,
            // 下面的選單
            bottomNavigationBar: NavigationBar(
              onDestinationSelected: (int index) {
                setState(() {
                  currentPage.widgetStack.clear();
                  currentPage.setPage(index);
                });
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              height: navbarHeight,
              indicatorColor: const Color.fromRGBO(239, 190, 190, 1.0),
              selectedIndex: currentPage.getCurrentPage(),
              destinations: bottomAppbar,
            ),

            floatingActionButton: myFloatingButton,
            floatingActionButtonLocation: fabLocation,
          )),
      if (updateAssetsService.isDownloading)
        Positioned(
          top: screenHeight * 0.05,
          left: screenWidth * 0.07,
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const DownloadPage(), // Replace this with your page
                ),
              );
            },
            child: ValueListenableBuilder<double>(
              valueListenable: updateAssetsService.downloadProgress,
              builder: (context, value, child) {
                if (value > 0.0 && value < 1.0) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10.0, vertical: 10.0),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(6.0),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.download,
                            color: Colors.white, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${(value * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              decoration: TextDecoration.none),
                        ),
                      ],
                    ),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              },
            ),
          ),
        ),
    ]);
  }

  refresh() {
    setState(() {});
  }
}

class FloatingButtonCustomLocation extends FloatingActionButtonLocation {
  late FloatingActionButtonLocation location;
  late final double offsetX;
  late final double offsetY;

  FloatingButtonCustomLocation(this.location,
      {this.offsetX = 0, this.offsetY = 0});

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    Offset offset = location.getOffset(scaffoldGeometry);
    return Offset(offset.dx + offsetX, offset.dy + offsetY);
  }
}
