import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:upgrader/upgrader.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart'; //頁面多語言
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
  await FirebaseAppCheck.instance.activate(androidProvider: AndroidProvider.playIntegrity);

  // // 錯誤設定
  //   // FlutterError.onError = (details) {
  //   //   errorAlertPopOut();
  //   // };

  await EasyLocalization.ensureInitialized();

  // 用 easyLocalization 把 MyApp 包起來，如此一來就可以選擇多種語言，字串只需要使用 STH.tr() 即可切換語言
  final platformDispatcher = WidgetsBinding.instance.platformDispatcher;
  Locale systemLocale = platformDispatcher.locale;
  Locale? startLocale;
  if (systemLocale.languageCode.startsWith('zh')) {
    startLocale = const Locale('zh', '');
  } else if (systemLocale.languageCode.startsWith('id')) {
    startLocale = const Locale('id', '');
  } else if (systemLocale.languageCode.startsWith('en')) {
    startLocale = const Locale('en', '');
  } else {
    startLocale = null; // 讓 EasyLocalization 自動加載保存的語言
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('zh', ''),
        Locale('id', ''),
        Locale('en', ''),
      ],
      useFallbackTranslations: true,
      path: 'assets/translations',
      fallbackLocale: const Locale('en', ''),
      saveLocale: true,
      startLocale: startLocale,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // Clear saved settings to force showing the update dialog
    //Upgrader.clearSavedSettings();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ));

    return MaterialApp(
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.red,
        primarySwatch: Colors.red,
      ),
      home: UpgradeAlert(
        dialogStyle: UpgradeDialogStyle.cupertino,  // or UpgradeDialogStyle.material for Android
        child: const DiverseHomeLogin(),
        showIgnore: false,  // Disable the "Ignore" button
        showLater: true,  // Allow "Later" option so the user can postpone, but it will show again next time
        canDismissDialog: false,  // Prevent dismissing the dialog by tapping outside
        shouldPopScope: () => false,  // Prevent the back button from dismissing the dialog
      ),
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
