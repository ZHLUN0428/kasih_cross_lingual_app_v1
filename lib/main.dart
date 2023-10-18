import 'dart:io';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart'; // 頁面多語言
import 'package:flutter/services.dart';

// 登入需求
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'diverse_flow.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
void main() async {
  // firebase 初始化
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // 錯誤設定
  FlutterError.onError = (details) {
    errorAlertPopOut();
  };
  await EasyLocalization.ensureInitialized();
  // 用 easyLocalization 把 MyApp 包起來，如此一來就可以選擇多種語言，字串只需要使用 STH.tr() 即可切換語言
  runApp(EasyLocalization(
    supportedLocales: const [
      Locale('zh', ''),
      Locale('id', ''),
      Locale('en', '')
    ],
    path: 'assets/translations',
    fallbackLocale: const Locale('en', ''),
    saveLocale: true,
    child: const MyApp(),
  ));
  // runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    // TODO: 安卓上面可以，之後去其他設定看看
    if (Platform.isAndroid) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    } else if (Platform.isIOS) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ));

    return ScreenUtilInit(
      designSize: const Size(412.0, 852.0),
      builder: (context, child) {
        return MaterialApp(
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primaryColor: Colors.red,
            primarySwatch: Colors.red,
          ),
          // 根據有沒有登入，會進入一個分流頁面，這個分流頁面將會寫在最外面
          home: const DiverseHomeLogin(),
        );
      },
    );
  }
}

void errorAlertPopOut() async {
  return showDialog<void>(
    context: navigatorKey.currentContext!,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text("ALERT_ERROR_TITLE".tr()),
        content: Text("ALERT_ERROR_CONTENT".tr()),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              // 在这里可以添加对话框中按钮的逻辑
              Navigator.of(context).pop();
            },
            child: Text("ALERT_ACCEPT".tr()),
          ),
        ],
      );
    },
  );
}
