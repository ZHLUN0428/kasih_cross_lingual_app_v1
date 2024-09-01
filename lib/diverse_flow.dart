// 這個檔案用來區分現在是否為登入狀況，選擇性放出 app 前面會有的廣告等資訊
// 以後可以在此分流更多資料
// 像是選擇是否需要每次登進去 app 都要撥出這些東西等等

import 'package:flutter/material.dart';

import 'home_scaffold_page.dart';
import 'controls/control_page_and_auth.dart';
import 'loggingPage/sign_in_page.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class DiverseHomeLogin extends StatefulWidget {
  const DiverseHomeLogin({super.key});

  @override
  State<DiverseHomeLogin> createState() => _WidgetTreeState();
}

class _WidgetTreeState extends State<DiverseHomeLogin> {
  @override
  Widget build(BuildContext context) {
    return const HomePageScaffold();
  }
  // ToDo 以下是加入登入頁面判斷的部分，目前是無需登入直接進去app
  //   return StreamBuilder(
  //       stream: Auth().authStateChanges,
  //       builder: (context, snapshot) {
  //         if (snapshot.connectionState == ConnectionState.waiting) {
  //           return const CircularProgressIndicator();
  //         } else if (snapshot.hasData) {
  //           return const HomePageScaffold();
  //         } else {
  //           return const LoggingPage();
  //         }
  //       });
  // }
}
