import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';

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

  final List<Widget> _pages = const [
    HomePage(),
    TranslatePage(),
    ResourcePage(),
    SettingsPage(),
  ];

  // 選中時 icon 背景 → 淡灰色
  static final _selectedIconBg = Colors.grey[300];

  @override
  void initState() {
    super.initState();

    // Call the async function to check and update assets
    _checkAndUpdateAssets(context);
  }

  Future<void> _checkAndUpdateAssets(BuildContext context) async {
    final updateAssetsService =
      Provider.of<UpdateAssetsService>(context, listen: false);
    try {
      await updateAssetsService.compareMetadata();
      await updateAssetsService.loadClientMetadataVersion();
    } catch (e) {
      print('An error occurred during asset check: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kasih App',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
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
      home: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor:Colors.red,
          elevation: 0,
          title: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 24), // 限制 Logo 區塊高度
            child: Image.asset(
              "assets/backgrounds/KasihLogo.png",
              fit: BoxFit.contain,
            ),
          ),
        ),
        body: _pages[_currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: [
            _navItem(
              icon: Icons.home,
              label: "MAIN_BOTTOMBAR_HOME_BTN".tr(),
            ),
            _navItem(
              icon: Icons.translate,
              label: "MAIN_BOTTOMBAR_TRANSLATE_BTN".tr(),
            ),
            _navItem(
              icon: Icons.apps,
              label: "MAIN_BOTTOMBAR_RESOURCE_BTN".tr(),
            ),
            _navItem(
              icon: Icons.settings,
              label: "MAIN_BOTTOMBAR_ACCOUNT_BTN".tr(),
            ),
          ],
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
