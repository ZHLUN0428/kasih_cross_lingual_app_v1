import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/resourcePage/resource_main_page.dart';
import 'package:kasih_cross_lingual_app/translationPage/translate_main_page.dart';
import 'package:record/record.dart';
import 'utils/sound_player.dart';
import 'control_page_and_auth.dart';
import 'homePage/home_page.dart'; // 主目錄
import 'setConfig/set_config_page.dart'; // 個人化設定

// 以下為 home page 的骨幹，設計好的頁面都在以下新增
// 盡量不要動到 config
class HomePageScaffold extends StatefulWidget {
  const HomePageScaffold({super.key});

  @override
  State<HomePageScaffold> createState() => _HomePageScaffoldState();
}

class _HomePageScaffoldState extends State<HomePageScaffold> {
  // 錄音的功能先在這邊 init
  bool isRecord = false; //當前是否正在錄音
  String audioPath = ""; // 暫時資料夾
  String base64String = ""; // 把她轉換成 b64encoding String 之後存起來
  AudioEncoder encoder = AudioEncoder.wav;
  final player = SoundPlayer(); //音檔播放器

  // NOTE all variable
  late IndexControl currentPage;
  late Widget _body;
  // floating action button 設定，為了讓他不要動，所以寫在最外面，這樣一來就不會切換頁面而使 build 重新啟動

  final FloatingActionButtonLocation fabLocation = FloatingButtonCustomLocation(
    FloatingActionButtonLocation.centerDocked,
    offsetX: 0,
    offsetY: 15,
  );

  // 基本目錄都在這邊做設定
  List<Widget> _buildScreen() {
    return [
      HomePage(
        // 主頁
        currentPage: currentPage,
      ),
      TranslateMainPage(
        // 翻譯頁面
        currentPage: currentPage,
      ),
      ResourcePage(
        // 資源頁面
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
      // NOTE: 如果他們覺得按鈕擋了 其他按鈕，這邊可以新增 sizedbox 來拉長寬度，不過 body 要換成另外一個
      NavigationDestination(
        icon: const Icon(Icons.difference),
        label: "MAIN_BOTTOMBAR_RESOURCE_BTN".tr(),
      ),
      NavigationDestination(
        icon: const Icon(Icons.person),
        label: "MAIN_BOTTOMBAR_ACCOUNT_BTN".tr(),
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    player.init();

    if (Platform.isIOS) {
      encoder = AudioEncoder.pcm16bit;
    } else {
      encoder = AudioEncoder.wav;
    }

    currentPage = IndexControl(0, refresh, false, context);
  }

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double appbarHeight = contextHeight * 0.08; // 設定上面高度
    final double navbarHeight = contextHeight * 0.1; // 設定底下高度
    final record = Record();
    List<Widget> differentPages = _buildScreen();
    List<Widget> bottomAppbar = _buildBottomAppbar();

    final dynamic myFloatingButton = SizedBox(
      height: contextWidth * 0.15,
      width: contextWidth * 0.15,
      child: GestureDetector(
        onLongPressStart: (_) async {
          // 開始錄音
          print("d\dd\d\d\\n");
          if (await record.hasPermission()) {
            Directory tempDir = await getTemporaryDirectory();
            audioPath = '${tempDir.path}/record.wav';
            debugPrint(audioPath);

            await record.start(
              numChannels: 1,
              path: audioPath,
              encoder: encoder,
              bitRate: 128000,
              samplingRate: 16000,
            );

            setState(() {
              isRecord = true;
            });
          }
        },
        onLongPressEnd: (_) async {
          // 停止錄音
          await record.stop();
          var fileBytes = await File(audioPath).readAsBytes();
          setState(() {
            base64String = base64Encode(fileBytes);
            currentPage.setB64String(base64String);
            isRecord = false;
          });
        },
        child: FloatingActionButton(
          onPressed: () {},
          child: const Icon(
            Icons.mic_rounded,
            size: 50.0,
          ),
        ),
      ),
    );

    _body = currentPage.isBackward
        ? currentPage.getCurrentWidget()
        : differentPages[currentPage.getCurrentPage()];

    return WillPopScope(
        onWillPop: () async => false,
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: appbarHeight,
            flexibleSpace: SizedBox(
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
                                icon: const Icon(Icons.arrow_back_sharp))
                            : const SizedBox())),
                Container(
                    margin: EdgeInsets.only(top: contextHeight * 0.02),
                    alignment: Alignment.center,
                    child: currentPage.getCurrentPage() == 0
                        ? const Image(
                            image: AssetImage(
                                "assets/backgrounds/Home_KasihLogo.png"))
                        : const Image(
                            // TODO 改成相對應的字
                            image: AssetImage(
                                "assets/backgrounds/Home_KasihLogo.png"))),
                Expanded(child: Container())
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
        ));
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
