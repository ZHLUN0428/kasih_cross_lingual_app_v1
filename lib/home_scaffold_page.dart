import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/resourcePage/resource_main_page.dart';
import 'package:kasih_cross_lingual_app/translationPage/translate_main_page.dart';
import 'package:circle_flags/circle_flags.dart';
import 'package:kasih_cross_lingual_app/translationPage/translate_record_page.dart';
import 'control_page_and_auth.dart';
import 'homePage/home_page.dart'; // 主目錄
import 'setConfig/set_config_page.dart'; // 個人化設定
import 'translationPage/translate_record_page.dart';
import 'translationPage/translate_favorite.dart';
import 'package:kasih_cross_lingual_app/translation_record.dart';
// 以下為 home page 的骨幹，設計好的頁面都在以下新增
// 盡量不要動到 config
class HomePageScaffold extends StatefulWidget {
  const HomePageScaffold({
    Key?key,
  });

  @override
  State<HomePageScaffold> createState() => _HomePageScaffoldState();
}
// List<TranslationRecord> translationHistory = translationHistory;
// List<bool> staricon = staricon;
class _HomePageScaffoldState extends State<HomePageScaffold> {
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
        currentPage: currentPage,
      ),
      TranslateMainPage(
        currentPage: currentPage,
      ), // TODO: 翻譯頁面

      ResourcePage(
        currentPage: currentPage,
      ),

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

  void goToFavorite(translationHistory){

  }
  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double appbarHeight = contextHeight * 0.08; // 設定上面高度
    final double navbarHeight = contextHeight * 0.1; // 設定底下高度
    List<Widget> differentPages = _buildScreen();
    List<Widget> bottomAppbar = _buildBottomAppbar();
    final dynamic myFloatingButton = SizedBox(
      height: contextWidth * 0.15,
      width: contextWidth * 0.15,
      child: GestureDetector(
        onLongPress: () {
          // ignore: avoid_print
          print(1); // TODO 錄音按鈕設置放這邊
          // animation Here
        },
        child: FloatingActionButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (context) => RecordPage()),
            );
          },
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

                    //judge if currentPage.getCurrentPage is 1,and if is page 1 add iconbutton
                        :  currentPage.getCurrentPage() == 1
                            ?Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween ,
                              children: [
                                const Image(
                                  image:AssetImage("assets/backgrounds/Home_KasihLogo.png"),
                                ),
                                IconButton(
                                  icon:const Icon(Icons.grade_outlined),
                                  onPressed: (){
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                          builder:(context){
                                            return FavoritePage(
                                              translationHistory: currentPage.translationHistory,
                                              staricon: currentPage.staricon,
                                            );
                                          },
                                      ),
                                    );
                                  },
                                ),
                              ],
                            )
                            :const Image(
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
