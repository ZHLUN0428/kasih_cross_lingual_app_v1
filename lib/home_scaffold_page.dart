import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/download_page.dart';
import 'package:kasih_cross_lingual_app/functions/card_tutorial.dart';
import 'package:kasih_cross_lingual_app/main.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/live_learn_area.dart';
import 'package:kasih_cross_lingual_app/resourcePage/resource_main_page.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/search_page.dart';
import 'package:kasih_cross_lingual_app/translationPage/translate_main_page.dart';
import 'package:kasih_cross_lingual_app/update_assets_service.dart';
import 'package:provider/provider.dart';
import 'controls/control_audio_transHistory.dart';
import 'controls/control_page_and_auth.dart';
import 'homePage/home_page.dart'; // 主目錄
import 'setConfig/set_config_page.dart'; // 個人化設定
import 'package:record/record.dart';
import 'package:kasih_cross_lingual_app/rating_dialog.dart';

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
        padding: const EdgeInsets.only(), // This moves the button right
        child: NavigationDestination(
          icon: const Icon(Icons.translate),
          label: "MAIN_BOTTOMBAR_TRANSLATE_BTN".tr(),
        ),
      ),
      // Add Padding to the Resource button to push it left
      Padding(
        padding: const EdgeInsets.only(), // This moves the button left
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


  // Build dialog for page details and button to show tutorial
  Future<void> showPageDetailsDialog(BuildContext context, double contextWidth, double contextHeight) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          insetPadding: EdgeInsets.symmetric(
            horizontal: contextWidth * 0.1,  // controls width
            vertical: contextHeight * 0.2,  // controls height
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "RES_CHATBOT".tr(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "RES_CHATBOT_PAGE_DETAILS".tr(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  icon: const Icon(Icons.school),
                  label: Text("RES_START_TUTORIAL".tr()),
                  onPressed: () {
                    Navigator.of(context).pop(); // close the dialog
                    Provider.of<TutorialState>(context, listen: false)
                        .triggerChatBotTutorial();
                  },
                ),
              ],
            ),
          ),
        );
      });
  }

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
              child: () {
                if (currentPage.getCurrentPage() == 1 &&
                    currentPage.getCurrentWidget().toString() !=
                        'TranslateHistoryPage') {
                  return Container(
                    alignment: Alignment.centerRight,
                    margin: EdgeInsets.only(right: contextHeight * 0.02),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.info,
                            size: contextWidth * 0.1,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            Provider.of<TutorialState>(context, listen: false)
                                .triggerTutorial();
                          },
                        ),
                      ],
                    ),
                  );
                } 
                else if (currentPage.getCurrentPage() == 2 && currentPage.getCurrentWidget().toString() == 'ChatbotPage') {       // For SocialResourcesPage/chatbot.dart tutorial
                  return Container(
                    alignment: Alignment.centerRight,
                    margin: EdgeInsets.only(right: contextHeight * 0.02),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.info,
                            size: contextWidth * 0.1,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            showPageDetailsDialog(context, contextWidth, contextHeight);
                          },
                        ),
                      ],
                    ),
                  );
                } 
                else {
                  return const SizedBox();
                }
              }(),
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
    final double navbarHeight = contextHeight * 0.1;
    double _scaledFontSize(BuildContext context, double baseSize) {
      final textScaleFactor = MediaQuery.of(context).textScaleFactor;
      return baseSize / textScaleFactor;
    }

    return PreferredSize(
      preferredSize: Size.fromHeight(appbarHeight),
      child: AppBar(
        backgroundColor: Colors.red,
        toolbarHeight: appbarHeight,
        flexibleSpace: Container(
          margin: EdgeInsets.only(
              left: contextWidth * 0.03, top: contextHeight * 0.02),
          child: Row(
            children: [
              // Back button
              IconButton(
                onPressed: () {
                  currentPage.pagePop();
                },
                icon: const Icon(
                  Icons.arrow_back_sharp,
                  color: Colors.white,
                ),
              ),
              Align(
                alignment:
                    Alignment.centerLeft, // Vertically align within AppBar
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
                                      currentPage.widgetStack.clear();
                                      currentPage.setPage(index);
                                    });
                                    Navigator.of(context)
                                        .popUntil((route) => route.isFirst);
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
                    width: contextWidth * 0.67,
                    height: appbarHeight * 0.65,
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
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: _scaledFontSize(context, 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Consumer2<inCardState, UpdateAssetsService>(
                builder: (context, cardState, assetService, child) {
                  if (cardState.isInCardsLayout &&
                      assetService.assetsIsUpToDate.value) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TutorialPage(),
                          ),
                        );
                      },
                      child: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            "i",
                            style: TextStyle(
                              fontSize: _scaledFontSize(context, 20),
                              color: Colors.grey[700],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                  return const SizedBox();
                },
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

            // floatingActionButton: myFloatingButton,
            // floatingActionButtonLocation: fabLocation,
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
