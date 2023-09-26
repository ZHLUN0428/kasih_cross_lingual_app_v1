import 'package:connectivity_alert_widget/connectivity_alert_widget.dart'; // 顯示目前 status
import 'package:battery_plus/battery_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'homePage/homePage.dart'; // 主目錄
import 'translationPage/translate_main_page.dart';
import 'control_page_index.dart';

// 以下為 home page 的骨幹，設計好的頁面都在以下新增
// 盡量不要動到 config
class HomePageScaffold extends StatefulWidget {
  const HomePageScaffold({super.key});

  @override
  State<HomePageScaffold> createState() => _HomePageScaffoldState();
}

class _HomePageScaffoldState extends State<HomePageScaffold> {
  // NOTE all variable
  late IndexControl currentPage;
  // 設定左上方時間
  late DateTime _currentTime;

  // ignore: unused_field
  late Timer _pageTimer;
  // 聽取電池
  final _battery = Battery();

  StreamSubscription<BatteryState>? _batteryStateSubscription;
  int _batteryLevel = 0;
  late Timer timer;

  // bool? _isInPowerSaveMode;
  // ignore: unused_field
  BatteryState? _batteryState;

  // floating action button 設定，為了讓他不要動，所以寫在最外面，這樣一來就不會切換頁面而使 build 重新啟動
  final dynamic myFloatingButton = SizedBox(
    height: 75.0,
    width: 75.0,
    child: GestureDetector(
      onLongPress: () {
        print(1); // TODO 錄音按鈕設置放這邊
        // animation Here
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

  final FloatingActionButtonLocation fabLocation = FloatingButtonCustomLocation(
    FloatingActionButtonLocation.centerDocked,
    offsetX: 0,
    offsetY: 0,
  );

  // 基本目錄都在這邊做設定
  List<Widget> _buildScreen() {
    return [
      HomePage(
        currentPage: currentPage,
      ), // TODO: 設計 homepage
      const TranslationMainPage(), // TODO: 翻譯頁面
      const UnderConstructionWidget(), // TODO: 資源頁面
      // TODO: 到時候如果有 backward 的需求，這邊要寫一個
      const UnderConstructionWidget() // TODO: 個人帳號管理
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
    getBatteryState();

    currentPage = IndexControl(0, refresh, false);
    _currentTime = DateTime.now();

    _pageTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      getBatteryLevel();
      setTime(timer);
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> differentPages = _buildScreen();
    List<Widget> bottomAppbar = _buildBottomAppbar();
    const double appbarHeight = 120.0; // 設定上面高度
    const double navbarHeight = 100.0; // 設定底下高度
    const double navbarTopHeight = 40.0; // 設定更上面的圖層

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        // 上面的 bar，這邊會給予主要頁面的資訊以及時間、wifi、connection、battery，以及 Title
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(appbarHeight),
          child: AppBar(
            centerTitle: true,
            backgroundColor: const Color.fromRGBO(217, 102, 102, 1.0),
            flexibleSpace: SizedBox(
              height: appbarHeight, // 设置AppBar的高度
              child: Column(
                children: [
                  Container(
                    color: const Color.fromRGBO(217, 102, 102, 1.0),
                    height: navbarTopHeight,
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 10,
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${_currentTime.hour}:${_currentTime.minute.toString().padLeft(2, '0')}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Align(
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.circle_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Row(
                              children: [
                                const Expanded(child: SizedBox()),
                                ConnectivityAlertWidget(
                                  onlineWidget: const Icon(
                                      Icons.signal_wifi_4_bar,
                                      color: Colors.white),
                                  offlineWidget: const Icon(
                                      Icons
                                          .signal_wifi_connected_no_internet_4_rounded,
                                      color: Colors.white),
                                ),
                                Icon(
                                  _batteryLevel > 50
                                      ? Icons.battery_full
                                      : Icons.battery_4_bar_rounded,
                                  color: Colors.white,
                                )
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(
                          width: 10,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                      child: Row(
                    children: [
                      Expanded(
                          child: Container(
                              alignment: Alignment.centerLeft,
                              margin: const EdgeInsets.only(left: 10),
                              child: currentPage.isBackward
                                  ? const Icon(Icons.arrow_back_sharp)
                                  : const SizedBox())),
                      Container(
                        alignment: Alignment.center,
                        child: Text(
                          "HOME_APPBAR_TITLE_TXT".tr(),
                          style: const TextStyle(
                              fontSize: 24, color: Colors.white),
                        ),
                      ),
                      Expanded(child: Container())
                    ],
                  )),
                ],
              ),
            ),
          ),
        ),
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: false,
        // 不要讓鍵盤擠壓頁面
        // body: differentPages[currentPageIndex > 2 ? currentPageIndex - 1 : currentPageIndex],    // NOTE: 這個就是如果上面被替換要換的 body
        body: differentPages[currentPage.getCurrentPage()],
        // 下面的選單
        bottomNavigationBar: NavigationBar(
          onDestinationSelected: (int index) {
            setState(() {
              // 我把floating 的按鈕寫在 list 中，所以 要跳過一個數字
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
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    if (_batteryStateSubscription != null) {
      _batteryStateSubscription!.cancel();
    }
  }

  void setTime(Timer timer) {
    setState(() {
      _currentTime = DateTime.now();
    });
  }

  void getBatteryState() {
    _batteryStateSubscription =
        _battery.onBatteryStateChanged.listen((BatteryState state) {
      setState(() {
        _batteryState = state;
      });
    });
  }

  getBatteryLevel() async {
    final level = await _battery.batteryLevel;
    setState(() {
      _batteryLevel = level;
    });
  }

  refresh() {
    setState(() {});
  }

// Future<void> checkBatterSaveMode() async {
//   final isInPowerSaveMode = await _battery.isInBatterySaveMode;
//   setState(() {
//     _isInPowerSaveMode = isInPowerSaveMode;
//   });
// }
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
