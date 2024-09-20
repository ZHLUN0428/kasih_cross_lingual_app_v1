import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/resourcePage/resource_main_page.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/search_page.dart';
import 'package:kasih_cross_lingual_app/translationPage/translate_favorite.dart';
import 'package:kasih_cross_lingual_app/translationPage/translate_main_page.dart';
import 'package:kasih_cross_lingual_app/update_assets_service.dart';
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

  // 動畫
  bool _isLongPressed = false;
  final UpdateAssetsService _updateAssetsService = UpdateAssetsService();
  // Asset update status
  bool assetsIsUpToDate = true; // Set to false to trigger the dialog
  bool _dialogShown = false; // To prevent showing the dialog multiple times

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
      )
    ];
  }

  // 底下 appbar 的參數都在這邊設定
  List<Widget> _buildBottomAppbar() {
    return [
      NavigationDestination(
        icon: const Icon(Icons.home_filled),
        label: "MAIN_BOTTOMBAR_HOME_BTN".tr(),
      ),
      NavigationDestination(
        icon: const Icon(Icons.translate),
        label: "MAIN_BOTTOMBAR_TRANSLATE_BTN".tr(),
      ),
      NavigationDestination(
        icon: const Icon(Icons.difference),
        label: "MAIN_BOTTOMBAR_RESOURCE_BTN".tr(),
      ),
      NavigationDestination(
        icon: const Icon(Icons.settings),
        label: "MAIN_BOTTOMBAR_ACCOUNT_BTN".tr(),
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
      _checkAndUpdateAssets();
    });
  }

  Future<void> _checkAndUpdateAssets() async {
    try {
      await _updateAssetsService.compareMetadata();

      // After awaiting, check the assetsIsUpToDate flag
      if (!_updateAssetsService.assetsIsUpToDate && !_dialogShown) {
        setState(() {
          _dialogShown = true;
        });
        _showDownloadDialog();
      }
    } catch (e) {
      print('An error occurred during asset check: $e');
      // Optionally, handle the error (e.g., show a message to the user)
    }
  }

  Future<void> _showRatingDialogIfNeeded(BuildContext context) async {
    await RatingDialog.checkAndShowSurvey(context); // RatingDialog 负责所有逻辑
  }

  String formatBytes(int bytes) {
    const int kilo = 1024;
    const int mega = kilo * 1024;
    const int giga = mega * 1024;

    if (bytes >= giga) {
      return (bytes / giga).toStringAsFixed(2) + ' GB';
    } else if (bytes >= mega) {
      return (bytes / mega).toStringAsFixed(2) + ' MB';
    } else if (bytes >= kilo) {
      return (bytes / kilo).toStringAsFixed(2) + ' KB';
    } else {
      return bytes.toString() + ' Bytes';
    }
  }

  // Implement the download dialog
  void _showDownloadDialog() {
    String bodyMessage = "HOME_DOWNLOAD_ASSETS_BODY".tr() +
        '\n' +
        'HOME_DOWNLOAD_ASSETS_DOWNLOAD_SIZE'.tr() +
        " : " +
        formatBytes(_updateAssetsService.updateSize);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('HOME_DOWNLOAD_ASSETS_TITLE'.tr()),
        content: Text(bodyMessage),
        actions: [
          TextButton(
            onPressed: () {
              _updateAssetsService.downloadAndUpdateAssets();
              Navigator.of(context).pop();
              // Update the assetsIsUpToDate flag
              setState(() {
                assetsIsUpToDate = true;
              });
            },
            child: Text('HOME_DOWNLOAD_ASSETS_DOWNLOAD'.tr()),
          ),
          TextButton(
            onPressed: () {
              // Handle cancel action
              Navigator.of(context).pop();
            },
            child: Text('HOME_DOWNLOAD_ASSETS_CANCEL'.tr()),
          ),
        ],
      ),
    );
  }

  void goToFavorite(translationHistory) {}

  @override
  Widget build(BuildContext context) {
    // 錄音使用

    final record = Record();
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    // ignore: unused_local_variable
    final double textScale = MediaQuery.of(context).textScaleFactor;
    final double appbarHeight = contextHeight * 0.08; // 設定上面高度
    final double navbarHeight = contextHeight * 0.1; // 設定底下高度

    List<Widget> differentPages = _buildScreen();
    List<Widget> bottomAppbar = _buildBottomAppbar();

    _body = currentPage.isBackward
        ? currentPage.getCurrentWidget()
        : differentPages[currentPage.getCurrentPage()];

    return Stack(
      children: [
        PopScope(
          canPop: false,
          onPopInvoked: (_) async {
            if (currentPage.canPop()) {
              currentPage.pagePop();
            }
          },
          child: Scaffold(
            appBar: AppBar(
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
                        image: AssetImage(
                          "assets/backgrounds/Home_KasihLogo.png",
                        ),
                      ),
                    ),
                    Expanded(
                      child: (currentPage.getCurrentPage() == 1 ||
                              currentPage.getCurrentPage() == 2)
                          ? Container(
                              alignment: Alignment.centerRight,
                              margin:
                                  EdgeInsets.only(right: contextHeight * 0.02),
                              child: IconButton(
                                icon: (currentPage.getCurrentPage() == 1
                                    ? Icon(
                                        Icons.star,
                                        size: contextWidth * 0.07,
                                        color: Colors.white,
                                      )
                                    : Icon(
                                        Icons.search,
                                        size: contextWidth * 0.07,
                                        color: Colors.white,
                                      )),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) {
                                        return (currentPage.getCurrentPage() ==
                                                1
                                            ? FavoritePage(
                                                translationControl:
                                                    translationControl,
                                              )
                                            : SearchPage(
                                                currentPage: currentPage));
                                      },
                                    ),
                                  ).then((value) => {setState(() {})});
                                },
                              ),
                            )
                          : const SizedBox(),
                    ),
                  ],
                ),
              ),
            ),
            backgroundColor: Colors.white,
            resizeToAvoidBottomInset: false,
            body: _body,
            bottomNavigationBar: NavigationBar(
              onDestinationSelected: (int index) {
                setState(() {
                  currentPage.setPage(index);
                });
              },
              height: navbarHeight,
              indicatorColor: const Color.fromRGBO(239, 190, 190, 1.0),
              selectedIndex: currentPage.getCurrentPage(),
              destinations: bottomAppbar,
            ),
          ),
        ),

        // **Only Show the Percentage Widget if isDownloading is true**
        if (_updateAssetsService.isDownloading)
          Positioned(
            top: 40, // Adjust as needed
            left: 20, // Adjust as needed
            child: GestureDetector(
              onTap: () {
                // Get the current progress value
                double progress = _updateAssetsService.downloadProgress.value;

                // Show the Tooltip overlay
                final overlay = Overlay.of(context);
                if (overlay != null) {
                  OverlayEntry overlayEntry = OverlayEntry(
                    builder: (context) => Positioned(
                      top: 45, // Position relative to the indicator
                      left: 80,
                      child: DownloadTooltip(
                        message: ('HOME_DOWNLOAD_ASSETS_DOWNLOADING'.tr() +
                            ' ${(progress * 100).toStringAsFixed(0)}%'),
                      ),
                    ),
                  );
                  overlay.insert(overlayEntry);

                  // Remove the overlay after 2 seconds
                  Future.delayed(Duration(seconds: 2), () {
                    overlayEntry.remove();
                  });
                }
              },
              child: ValueListenableBuilder<double>(
                valueListenable: _updateAssetsService.downloadProgress,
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
                          Icon(Icons.download, color: Colors.white, size: 16),
                          SizedBox(width: 4),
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
      ],
    );
  }

  refresh() {
    setState(() {});
  }
}

class DownloadTooltip extends StatelessWidget {
  final String message;

  const DownloadTooltip({required this.message, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Triangle Arrow pointing left
        CustomPaint(
          size: Size(15, 15), // Adjust size as needed
          painter: TrianglePainter(),
        ),
        // Tooltip Container
        Container(
          margin: const EdgeInsets.only(
              left: 4.0), // Space between triangle and container
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.8),
            borderRadius: BorderRadius.circular(6.0),
          ),
          child: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.0,
              decoration: TextDecoration.none, // Ensures no underline
            ),
          ),
        ),
      ],
    );
  }
}

class TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.8)
      ..style = PaintingStyle.fill; // Ensures the triangle is filled

    final path = Path();
    path.moveTo(size.width, 0); // Top-right corner
    path.lineTo(0, size.height / 2); // Center-left
    path.lineTo(size.width, size.height); // Bottom-right corner
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
