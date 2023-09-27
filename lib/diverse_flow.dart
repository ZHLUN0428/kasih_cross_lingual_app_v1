// 這個檔案用來區分現在是否為登入狀況，選擇性放出 app 前面會有的廣告等資訊
// 以後可以在此分流更多資料
// 像是選擇是否需要每次登進去 app 都要撥出這些東西等等
import 'package:flutter/material.dart';

import 'home_scaffold_page.dart';
import 'loggingPage/logging_page.dart';

class DiverseHomeLogin extends StatefulWidget {
  const DiverseHomeLogin({Key? key}) : super(key: key);

  @override
  State<DiverseHomeLogin> createState() => _WidgetTreeState();
}

class _WidgetTreeState extends State<DiverseHomeLogin> {
  @override
  Widget build(BuildContext context) {
    return const LoggingPage();
    // return const HomePageScaffold();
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
