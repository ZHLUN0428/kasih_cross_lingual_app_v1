import 'package:connectivity_alert_widget/connectivity_alert_widget.dart'; // 顯示目前 status
import 'package:battery_plus/battery_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'homePage/homePage.dart'; // 主目錄

// 以下為 home page 的骨幹，設計好的頁面都在以下新增
// 盡量不要動到 config
class HomePageScaffold extends StatefulWidget {
  const HomePageScaffold({super.key});

  @override
  State<HomePageScaffold> createState() => _HomePageScaffoldState();
}

class _HomePageScaffoldState extends State<HomePageScaffold> {
  // NOTE all variable
  int currentPageIndex = 0;
  // 設定左上方時間
  late DateTime _currentTime;
  late Timer _timer;

  // 聽取電池
  final _battery = Battery();
  late Timer _batteryTimer;
  BatteryState? _batteryState;
  StreamSubscription<BatteryState>? _batteryStateSubscription;
  int _batteryLevel = 0;
  late Timer timer;
  bool? _isInPowerSaveMode;

  // floating action button 設定，為了讓他不要動，所以寫在最外面，這樣一來就不會切換頁面而使 build 重新啟動
  final dynamic myFloatingButton = SizedBox(
    height: 75.0,
    width: 75.0,
    child: InkWell(
      onLongPress: () {
        print(1); // TODO 錄音按鈕設置放這邊
      },
      child: FloatingActionButton(
        onPressed: () {},
        child: const Icon(
          Icons.mic_rounded,
          size: 40.0,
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
      UnderConstructionWidget(), // TODO: 設計 homepage
      UnderConstructionWidget(), // TODO: 翻譯頁面
      UnderConstructionWidget(), // TODO: 資源頁面
      UnderConstructionWidget() // TODO: 個人帳號管理
    ];
  }

  // 底下 appber 的參數都在這邊設定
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

    _currentTime = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), setTime);
    _batteryTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      getBatteryLevel();
    });
  }

  void setTime(Timer timer) {
    setState(() {
      _currentTime = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> differentPages = _buildScreen();
    List<Widget> bottomAppbar = _buildBottomAppbar();
    const double appbarHeight = 130.0; // 設定上面高度
    const double navbarHeight = 78.0; // 設定底下高度
    const double navbarTopHeight = 40.0; // 設定更上面的圖層

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        // 上面的 bar，這邊會給予主要頁面的資訊以及時間、wifi、connection、battery，以及 Title
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(appbarHeight),
          child: Column(
            children: [
              Container(
                color: const Color.fromRGBO(217, 102, 102, 1.0),
                child: Row(
                  children: [
                    const SizedBox(
                      // 不要太左邊
                      width: 10,
                    ),
                    Expanded(
                      // 左邊時間
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${_currentTime.hour}:${_currentTime.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(color: Colors.white),
                        ), // 显示当前时间,
                      ),
                    ),
                    const Expanded(
                      // 中間點點
                      child: Align(
                        alignment: Alignment.center,
                        child: Icon(Icons.circle_rounded, color: Colors.white,),
                      ),
                    ),
                    Expanded(
                      // 右邊 連線以及電池
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          children: [
                            const Expanded(child: SizedBox()), // 擠壓至右邊
                            // wifi
                            ConnectivityAlertWidget(
                              onlineWidget:  const Icon(Icons.signal_wifi_4_bar, color: Colors.white),
                              offlineWidget: const Icon(Icons.signal_wifi_connected_no_internet_4_rounded, color: Colors.white),
                            ),
                            // TODO 找到行動網路的實作方法
                            Icon(     // TODO 這邊可以寫更多，例如正在充電的話給其他圖案
                              _batteryLevel < 50 ? Icons.battery_full : Icons.battery_4_bar_rounded,
                              color: Colors.white,
                            )
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(
                      // 不要太右邊
                      width: 10,
                    ),
                  ],
                ),
              ),
              // Container( // 這個 Container 用來設定設計師要的最上層的點點
              //   height: navbarTopHeight,
              //   width: double.infinity,
              //   color: const Color.fromRGBO(217, 102, 102, 1.0),
              //   child: const Icon(Icons.circle, color: Colors.white, size: navbarTopHeight - 10),
              // ),
              AppBar(
                centerTitle: true,
                backgroundColor: const Color.fromRGBO(217, 102, 102, 1.0), // 設計師要求的，要去 figma 上面看
                title: Text(
                  "HOME_APPBAR_TITLE_TXT".tr(),
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.black,
        resizeToAvoidBottomInset: false,
        // 不要讓鍵盤擠壓頁面
        // body: differentPages[currentPageIndex > 2 ? currentPageIndex - 1 : currentPageIndex],    // NOTE: 這個就是如果上面被替換要換的 body
        body: differentPages[currentPageIndex],
        // 下面的選單
        bottomNavigationBar: NavigationBar(
          onDestinationSelected: (int index) {
            setState(() {
              // 我把floating 的按鈕寫在 list 中，所以 要跳過一個數字
              currentPageIndex = index;
            });
          },
          height: navbarHeight,
          indicatorColor: const Color.fromRGBO(239, 190, 190, 1.0),
          selectedIndex: currentPageIndex,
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

  Future<void> checkBatterSaveMode() async {
    final isInPowerSaveMode = await _battery.isInBatterySaveMode;
    setState(() {
      _isInPowerSaveMode = isInPowerSaveMode;
    });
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