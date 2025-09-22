import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'app/app.dart';
import 'core/update/update_assets_service.dart';
import 'features/resources/models/in_card_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final platformDispatcher = WidgetsBinding.instance.platformDispatcher;
  Locale systemLocale = platformDispatcher.locale;

  // ✅ 根據系統語言決定 startLocale
  Locale startLocale;
  if (systemLocale.languageCode.startsWith('zh')) {
    startLocale = const Locale('zh', 'TW'); // 中文 → zh-TW
  } else if (systemLocale.languageCode.startsWith('id')) {
    startLocale = const Locale('id');       // 印尼文
  } else {
    startLocale = const Locale('en');       // 預設英文
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('zh', 'TW'),
        Locale('id'),
        Locale('en'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'), // 如果找不到翻譯 → 英文
      startLocale: startLocale,           // ✅ 用剛判斷的結果
      saveLocale: true,                   // ✅ 記住使用者切換過的語言
      child:
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UpdateAssetsService()),
          ChangeNotifierProvider(create: (_) => inCardState()),
          // ChangeNotifierProvider(create: (_) => TutorialState()),
        ],
        child: const KasihApp(),
      ),
    ),
  );
}
