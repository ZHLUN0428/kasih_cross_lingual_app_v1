// 這個檔案用來區分現在是否為登入狀況，選擇性放出 app 前面會有的廣告等資訊
// 以後可以在此分流更多資料
// 像是選擇是否需要每次登進去 app 都要撥出這些東西等等
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:persistent_bottom_nav_bar/persistent-tab-view.dart';

class DiverseHomeLogin extends StatefulWidget {
  const DiverseHomeLogin({Key? key}) : super(key: key);

  @override
  State<DiverseHomeLogin> createState() => _WidgetTreeState();
}

class _WidgetTreeState extends State<DiverseHomeLogin> {
  @override
  Widget build(BuildContext context) {
    return const HomePage();
  }
}

// 以下為 home page 的骨幹，設計好的頁面都在以下新增
// 盡量不要動到 config
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    PersistentTabController controller;
    controller = PersistentTabController(initialIndex: 0);
    const double appbarHeight = 130.0; // 設定上面高度
    const double navbarHeight = 78.0; // 設定底下高度
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        // 上面的 bar，這邊會給予主要頁面的資訊以及時間、wifi、connection、battery，以及 Title
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(appbarHeight),
          child: AppBar(
            centerTitle: true,
            backgroundColor: const Color.fromRGBO(217, 102, 102, 1.0),      // 設計師要求的，要去 figma 上面看

          ),
        ),
        backgroundColor: Colors.black,
        resizeToAvoidBottomInset: false, // 不要讓鍵盤擠壓頁面
        body: PersistentTabView(
          context,
          bottomScreenMargin: navbarHeight,
          navBarHeight: navbarHeight,
          controller: controller,
          screens: _buildScreen(),
          items: _navBarsItems(),
          confineInSafeArea: true,
          backgroundColor: Colors.white,
          // NOTE: 若要更改顏色從這邊改
          resizeToAvoidBottomInset: true,
          // This needs to be true if you want to move up the screen when keyboard appears. Default is true.
          hideNavigationBarWhenKeyboardShows: true,
          // Recommended to set 'resizeToAvoidBottomInset' as true while using this argument. Default is true.
          decoration: NavBarDecoration(
            borderRadius: BorderRadius.circular(10.0),
            colorBehindNavBar: Colors.green,
          ),
          popAllScreensOnTapOfSelectedTab: true,
          popActionScreens: PopActionScreensType.all,
          navBarStyle: NavBarStyle.style15, // NOTE:15 可以幫我們把中間的按鈕弄出來，但有時候會有問題
        ),
      ),
    );
  }

  List<Widget> _buildScreen() {
    return [
      const Placeholder(), // TODO: 設計 homepage
      const Text("幹尼娘"), // TODO: 翻譯頁面
      const Text("幹尼娘"), // TODO: 鏈結到翻譯頁面或是當作按鈕
      const Placeholder(), // TODO: 資源頁面
      const Text("機機大")  // TODO: 個人帳號管理
    ];
  }

  List<PersistentBottomNavBarItem> _navBarsItems() {
    return [
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.home_filled),
        title: 'MAIN_BOTTOMBAR_HOME_BTN'.tr(),
        activeColorPrimary: Colors.black,
        inactiveColorPrimary: Colors.black,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.translate),
        title: 'MAIN_BOTTOMBAR_TRANSLATE_BTN'.tr(),
        activeColorPrimary: Colors.black,
        inactiveColorPrimary: Colors.black,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.mic_rounded, color: Colors.white, size: 70),
        activeColorPrimary: Colors.red,
        inactiveColorPrimary: Colors.red,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.difference),
        title: 'MAIN_BOTTOMBAR_RESOURCE_BTN'.tr(),
        activeColorPrimary: Colors.black,
        inactiveColorPrimary: Colors.black,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.person),
        title: 'MAIN_BOTTOMBAR_ACCOUNT_BTN'.tr(),
        activeColorPrimary: Colors.black,
        inactiveColorPrimary: Colors.black,
      ),
    ];
  }
}

// 以下未來要新增的
// return StreamBuilder(
// stream: Auth().authStateChanges,
// builder: (context, snapshot) {
// // if (snapshot.hasData) {
// if (false)
// // return TranslationPage();
// return Placeholder();
// }
// else {
// return const LoginPage();
// }
// }
// )
