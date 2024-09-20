import 'dart:convert';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:avatar_glow/avatar_glow.dart';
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
        backgroundColor: Colors.red[50],
        title: Text('HOME_DOWNLOAD_ASSETS_TITLE'.tr()),
        content: Text(bodyMessage),
        actions: [
          Material(
            borderRadius: BorderRadius.circular(8.0), // Adjust radius as needed
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  'HOME_DOWNLOAD_ASSETS_CANCEL'.tr(),
                  style: TextStyle(color: Colors.black87),
                ),
              ),
            ),
          ),
          Material(
            borderRadius: BorderRadius.circular(8.0), // Adjust radius as needed
            child: Container(
              decoration: BoxDecoration(
                color: Colors.teal,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: TextButton(
                onPressed: () {
                  _updateAssetsService.downloadAndUpdateAssets();
                  Navigator.of(context).pop();
                  setState(() {
                    assetsIsUpToDate = true;
                  });
                },
                child: Text(
                  'HOME_DOWNLOAD_ASSETS_DOWNLOAD'.tr(),
                  style: TextStyle(color: Colors.black87),
                ),
              ),
            ),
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
                  .recognitionCurrentString(translationControl);

              if (value[0].isEmpty) {
                translationControl.setCurrentInput("Empty, please try again");
                translationControl.setCurrentTranslation("");
                refresh();
                return;
              }

              TranslationRecord transLog = TranslationRecord(
                input: value[0],
                translatedText: value[1],
                audioPath: value[2],
                targetLanguage: value[3],
              );
              translationControl.append(transLog);
              currentPage.sendAnalyticTranslation(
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
                                      ))
                                  : const SizedBox())),
                      Container(
                          alignment: Alignment.center,
                          child: const Image(
                              image: AssetImage(
                                  "assets/backgrounds/Home_KasihLogo.png"))
                          //judge if currentPage.getCurrentPage is 1,and if is page 1 add iconbutton
                          ),
                      Expanded(
                          child: (currentPage.getCurrentPage() == 1 ||
                                  currentPage.getCurrentPage() == 2)
                              ? (Container(
                                  alignment: Alignment.centerRight,
                                  margin: EdgeInsets.only(
                                      right: contextHeight * 0.02),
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
                                            return (currentPage
                                                        .getCurrentPage() ==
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
                                ))
                              : const SizedBox())
                    ],
                  )),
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
                  currentPage.setPage(index);
                });
              },
              height: navbarHeight,
              indicatorColor: const Color.fromRGBO(239, 190, 190, 1.0),
              selectedIndex: currentPage.getCurrentPage(),
              destinations: bottomAppbar,
            ),

            floatingActionButton: myFloatingButton,
            floatingActionButtonLocation: fabLocation,
          )),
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
    ]);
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
