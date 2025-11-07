import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';

import 'package:kasih_cross_lingual_app/app/appBar.dart';
import '../core/update/update_assets_service.dart';
import '../features/home/presentation/home_page.dart';
import '../features/translate/presentation/translate_page.dart';
import '../features/resources/presentation/resource_page.dart';
import '../features/settings/presentation/settings_page.dart';

class KasihApp extends StatefulWidget {
  const KasihApp({super.key});

  @override
  State<KasihApp> createState() => _KasihAppState();
}

class _KasihAppState extends State<KasihApp> {
  int _currentIndex = 0;

  // 選中時 icon 背景 → 淡灰色
  static final _selectedIconBg = Colors.grey[300];

  @override
  void initState() {
    super.initState();
    _checkAndUpdateAssets(context);
  }

  Future<void> _checkAndUpdateAssets(BuildContext context) async {
    final updateAssetsService =
        Provider.of<UpdateAssetsService>(context, listen: false);
    try {
      await updateAssetsService.compareMetadata();
      await updateAssetsService.loadClientMetadataVersion();
    } catch (e) {
      // ignore: avoid_print
      print('An error occurred during asset check: $e');
    }
  }

  /// 依目前 index + 語言碼動態建立頁面，並綁定 Key 以確保語言變更時重建 subtree
  Widget _buildCurrentPage(String localeCode) {
    switch (_currentIndex) {
      case 0:
        return HomePage(key: ValueKey('home_$localeCode'));
      case 1:
        return TranslatePage(key: ValueKey('translate_$localeCode'));
      case 2:
        return ResourcePage(key: ValueKey('resource_$localeCode'));
      case 3:
      default:
        return SettingsPage(key: ValueKey('settings_$localeCode'));
    }
  }

  @override
Widget build(BuildContext context) {
  final locale = context.locale;
  final localeCode = locale.languageCode; // 'zh' / 'id' / 'en'

  return MaterialApp(
    key: ValueKey('app_$localeCode'), // 🔑 語言變更時，整個 MaterialApp 重建
    title: 'Kasih App',
    debugShowCheckedModeBanner: false,
    localizationsDelegates: context.localizationDelegates,
    supportedLocales: context.supportedLocales,
    locale: locale,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white,
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.grey[100],
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black54,
        selectedIconTheme: const IconThemeData(color: Colors.black),
        unselectedIconTheme: const IconThemeData(color: Colors.black),
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    ),
    home: KeyedSubtree( // 🔑 包住 Scaffold，語言變更時替換掉 subtree
      key: ValueKey('scaffold_$localeCode'),
      child: Scaffold(
        appBar: buildAppBar(context),
        body: KeyedSubtree(
          key: ValueKey('body_${_currentIndex}_$localeCode'),
          child: _buildCurrentPage(localeCode),
        ),
        bottomNavigationBar: BottomNavigationBar(
          key: ValueKey('bn_$localeCode'), // 🔑 很關鍵：強制底欄在語言變更時重建
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: [
            _navItem(icon: Icons.home,      label: "MAIN_BOTTOMBAR_HOME_BTN".tr()),
            _navItem(icon: Icons.translate, label: "MAIN_BOTTOMBAR_TRANSLATE_BTN".tr()),
            _navItem(icon: Icons.apps,      label: "MAIN_BOTTOMBAR_RESOURCE_BTN".tr()),
            _navItem(icon: Icons.settings,  label: "MAIN_BOTTOMBAR_ACCOUNT_BTN".tr()),
          ],
        ),
      ),
    ),
  );
}

  BottomNavigationBarItem _navItem({
    required IconData icon,
    required String label,
  }) {
    return BottomNavigationBarItem(
      icon: _pillIcon(icon, active: false),
      activeIcon: _pillIcon(icon, active: true),
      label: label,
    );
  }

  Widget _pillIcon(IconData icon, {required bool active}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: active ? _selectedIconBg : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(icon, size: 24, color: Colors.black),
    );
  }
}
