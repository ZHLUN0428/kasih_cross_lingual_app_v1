import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart'; // 用來調整高度
import 'package:kasih_cross_lingual_app/translatePage/translate_main_page.dart';

import 'control_page_and_auth.dart';
import 'homePage/home_page.dart'; // 主目錄
import 'translationPage/translate_main_page.dart';
import 'setConfig/set_config_page.dart'; // 個人化設定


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
  late Widget _body;
  // floating action button 設定，為了讓他不要動，所以寫在最外面，這樣一來就不會切換頁面而使 build 重新啟動
  final dynamic myFloatingButton = SizedBox(
    height: 75.0,
    width: 75.0,
    child: GestureDetector(
      onLongPress: () {
        // ignore: avoid_print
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
      ),
      TranslateMainPage(
         currentPage: currentPage,
      ), // TODO: 翻譯頁面
      const UnderConstructionWidget(), // TODO: 資源頁面

      SetConfigPage(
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

    currentPage = IndexControl(0, refresh, false, context);
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> differentPages = _buildScreen();
    List<Widget> bottomAppbar = _buildBottomAppbar();
    final double appbarHeight = 70.0.h; // 設定上面高度
    final double navbarHeight = 80.0.h; // 設定底下高度
    _body = currentPage.isBackward
        ? currentPage.getCurrentWidget()
        : differentPages[currentPage.getCurrentPage()];

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        // 上面的 bar，這邊會給予主要頁面的資訊以及時間、wifi、connection、battery，以及 Title
// <<<<<<< HEAD
//         appBar: PreferredSize(
//           preferredSize: const Size.fromHeight(appbarHeight),
//           child: AppBar(
//             centerTitle: true,
//             backgroundColor: const Color.fromRGBO(217, 102, 102, 1.0),
//             flexibleSpace: SizedBox(
//               height: appbarHeight, // 设置AppBar的高度
//               child: Column(
//                 children: [
//                   Container(
//                     color: const Color.fromRGBO(217, 102, 102, 1.0),
//                     height: navbarTopHeight,
//                     child: Row(
//                       children: [
//                         const SizedBox(
//                           width: 10,
//                         ),
//                         Expanded(
//                           child: Align(
//                             alignment: Alignment.centerLeft,
//                             child: Text(
//                               '${_currentTime.hour}:${_currentTime.minute.toString().padLeft(2, '0')}',
//                               style: const TextStyle(color: Colors.white),
//                             ),
//                           ),
//                         ),
//                         const Expanded(
//                           child: Align(
//                             alignment: Alignment.center,
//                             child: Icon(
//                               Icons.circle_rounded,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                         Expanded(
//                           child: Align(
//                             alignment: Alignment.centerRight,
//                             child: Row(
//                               children: [
//                                 const Expanded(child: SizedBox()),
//                                 ConnectivityAlertWidget(
//                                   onlineWidget: const Icon(
//                                       Icons.signal_wifi_4_bar,
//                                       color: Colors.white),
//                                   offlineWidget: const Icon(
//                                       Icons
//                                           .signal_wifi_connected_no_internet_4_rounded,
//                                       color: Colors.white),
//                                 ),
//                                 Icon(
//                                   _batteryLevel > 50
//                                       ? Icons.battery_full
//                                       : Icons.battery_4_bar_rounded,
//                                   color: Colors.white,
//                                 )
//                               ],
//                             ),
//                           ),
//                         ),
//                         const SizedBox(
//                           width: 10,
//                         ),
//                       ],
//                     ),
//                   ),
//                   Expanded(
//                       child: Container(
//                     alignment: Alignment.center,
//                     child: Text( //TODO
//                       "HOME_APPBAR_TITLE_TXT".tr(),
//                       style: const TextStyle(fontSize: 24, color: Colors.white),
//                     ),
//                   ))
//                 ],
//=======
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
                alignment: Alignment.center,
                child: Text(
                  "HOME_APPBAR_TITLE_TXT".tr(),
                  style: const TextStyle(fontSize: 24, color: Colors.white),
                ),
//>>>>>>> df835123bb896c926e10ad510ecea717cdf44776
              ),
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
