// 這個檔案用來區分現在是否為登入狀況，選擇性放出 app 前面會有的廣告等資訊
// 以後可以在此分流更多資料
// 像是選擇是否需要每次登進去 app 都要撥出這些東西等等
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
// 主目錄
import 'homePage/homePage.dart';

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
  int currentPageIndex = 0;
  static final GlobalKey<FormState> _floatKey = GlobalKey<FormState>();

  // floating action button 設定，為了讓他不要動，所以寫在最外面，這樣一來就不會切換頁面而使 build 重新啟動
  final dynamic myFloatingButton = SizedBox(
    height: 75.0,
    width: 75.0,
    child: InkWell(
      onLongPress: (){print(1);},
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
       UnderConstructionWidget()  // TODO: 個人帳號管理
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
      // FloatingActionButton(
      //   onPressed: (){},
      //   tooltip: 'Increment',
      //   elevation: 4.0,
      //   child: const Icon(Icons.add),
      // ),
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
  Widget build(BuildContext context) {
    List<Widget> differentPages = _buildScreen();
    List<Widget> bottomAppbar = _buildBottomAppbar();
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
            backgroundColor:
                const Color.fromRGBO(217, 102, 102, 1.0), // 設計師要求的，要去 figma 上面看
          ),
        ),
        backgroundColor: Colors.black,
        resizeToAvoidBottomInset: false,
        // 不要讓鍵盤擠壓頁面
        // body: differentPages[currentPageIndex > 2 ? currentPageIndex - 1 : currentPageIndex],
        body: differentPages[currentPageIndex],
        // 下面的選單
        bottomNavigationBar: NavigationBar(
          onDestinationSelected: (int index) {
            setState(() {
              // 我把floating 的按鈕寫在 list 中，所以 要跳過一個數字
              currentPageIndex = index;
            });
          },
          indicatorColor: const Color.fromRGBO(239, 190, 190, 1.0),
          selectedIndex: currentPageIndex,
          destinations: bottomAppbar,
        ),

        floatingActionButton: myFloatingButton,
        floatingActionButtonLocation: fabLocation,
      ),
    );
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
