import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:kasih_cross_lingual_app/update_assets_service.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:upgrader/upgrader.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'diverse_flow.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:kasih_cross_lingual_app/survey_popup.dart';

// Global variables to store version information
String currentVersion = '';
String latestVersion = '';
bool check = true; // Default value
bool condition = false; // Default value

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Debug the initial condition and check values
  debugPrint('Initial Condition: $condition, Initial Check: $check');

  // Lock the orientation to portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseAppCheck.instance
      .activate(androidProvider: AndroidProvider.playIntegrity);

  await EasyLocalization.ensureInitialized();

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
    startLocale = null;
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
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UpdateAssetsService()),
          ChangeNotifierProvider(create: (_) => inCardState()),
          ChangeNotifierProvider(create: (_) => TutorialState()),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  bool _upgraderInitialized = false;
  bool _upgradeAlertShown = false; // Track if the update dialog has been shown
  Upgrader? upgrader;
  SharedPreferences? prefs;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    prefs = await SharedPreferences.getInstance();

    debugPrint('Loaded Condition: $condition, Loaded Check: $check');
    debugPrint('Alert Shown: $_upgradeAlertShown');

    _initializeUpgrader();
    _getAppVersion();
  }

  Future<void> _initializeUpgrader() async {
    upgrader = Upgrader(messages: MyCustomUpgraderMessages());

    try {
      await upgrader!.initialize();
      debugPrint(
          'Current Installed Version: ${upgrader!.currentInstalledVersion}');
      debugPrint(
          'Latest Version from Store: ${upgrader!.currentAppStoreVersion}');

      setState(() {
        currentVersion = upgrader!.currentInstalledVersion ?? 'Unknown';
        latestVersion = upgrader!.currentAppStoreVersion ?? currentVersion;
        _upgraderInitialized = true;
      });

      // Reset debugDisplayAlways after the first dialog is shown.
      if (!check) {
        upgrader!.debugDisplayAlways = false;
      }
      debugPrint(
          'Should Display Upgrade (Upgrader Decision): ${upgrader!.shouldDisplayUpgrade()}');
      if (currentVersion != latestVersion && !_upgradeAlertShown && check) {
        debugPrint('Forcing upgrade dialog since versions differ.');
        condition = true;
        check = false;
        upgrader!.debugDisplayAlways = true;
      }

      if (upgrader!.shouldDisplayUpgrade() && !_upgradeAlertShown) {
        debugPrint("Upgrade will be displayed.");
      } else {
        debugPrint("No upgrade will be displayed.");
      }

      // Save state to SharedPreferences to persist across lifecycle changes
      await prefs!.setBool('check', check);
      await prefs!.setBool('condition', condition);
      await prefs!.setBool('upgradeAlertShown', _upgradeAlertShown);
    } catch (error) {
      debugPrint('Failed to initialize upgrader: $error');
    }
  }

  // Method to get current app version
  Future<void> _getAppVersion() async {
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        currentVersion = packageInfo.version;
        debugPrint('Current Version: $currentVersion');
      });
    } catch (e) {
      debugPrint('Failed to get current version: $e');
      setState(() {
        currentVersion = 'Unknown';
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('AppLifecycleState changed: $state');

    // Only trigger upgrade check when app is detached
    if (state == AppLifecycleState.inactive) {
      debugPrint(
          'App is detached. Checking if the update dialog needs to reappear.');
      _initializeUpgrader();
    } else {
      debugPrint('No upgrade check triggered for state: $state');
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("MyApp build() called!");
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ));

    return ToastificationWrapper(
      child: MaterialApp(
        navigatorKey: navigatorKey,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: Colors.red,
          primarySwatch: Colors.red,
        ),
        home: _buildHome(),
      ),
    );
  }

  Widget _buildHome() {
    debugPrint("Inside _buildHome()");

    if (!_upgraderInitialized) {
      debugPrint("Upgrader is not initialized yet...");
      return const Center(child: CircularProgressIndicator());
    }

    if (condition) {
      debugPrint("Condition met - Showing upgrade alert");
      condition = false;
      check = false;
      upgrader!.debugDisplayAlways = true;
      _upgradeAlertShown = true;

      debugPrint("Before scheduling survey popup...");

      // Delay survey popup to ensure the UI is built first
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(seconds: 0), () {
          if (navigatorKey.currentContext != null) {
            debugPrint("Showing survey popup...");
            SurveyPopup.show(navigatorKey.currentContext!);
          } else {
            debugPrint("Context is still null, survey popup not shown.");
          }
        });
      });

      return UpgradeAlert(
        dialogStyle: UpgradeDialogStyle.cupertino,
        showIgnore: false,
        showLater: true,
        canDismissDialog: false,
        shouldPopScope: () => false,
        upgrader: upgrader!,
        child: const DiverseHomeLogin(),
      );
    }

    return const DiverseHomeLogin();
  }


}

class MyCustomUpgraderMessages extends UpgraderMessages {
  @override
  String message(UpgraderMessage messageKey) {
    switch (messageKey) {
      case UpgraderMessage.body:
        return tr("UPDATE_MESSAGE_BODY", namedArgs: {
          'currentVersion': currentVersion,
          'latestVersion': latestVersion,
        });
      case UpgraderMessage.buttonTitleIgnore:
        return tr("UPDATE_BUTTON_IGNORE");
      case UpgraderMessage.buttonTitleLater:
        return tr("UPDATE_BUTTON_LATER");
      case UpgraderMessage.buttonTitleUpdate:
        return tr("UPDATE_BUTTON_UPDATE");
      case UpgraderMessage.prompt:
        return tr("UPDATE_PROMPT");
      case UpgraderMessage.title:
        return tr("UPDATE_TITLE");
      case UpgraderMessage.releaseNotes:
        return tr("UPDATE_RELEASE_NOTES");
      default:
        return message(messageKey);
    }
  }
}

FirebaseAnalytics analytics = FirebaseAnalytics.instance;

Future<void> sendAnalytic(
    String name, String? eventName, String? eventId) async {
  eventName != null
      ? await analytics.logEvent(
          name: name,
          parameters: <String, dynamic>{
            eventName: eventId,
          },
        )
      : await analytics.logEvent(
          name: name,
        );

  debugPrint(name);
  debugPrint('log analytics event succeeded');
}

class inCardState extends ChangeNotifier {
  bool isInCardsLayout = false;

  void setInCardsLayout(bool value) {
    Future.microtask(() {
      isInCardsLayout = value;
      notifyListeners();
    });
  }
}

class TutorialState extends ChangeNotifier {
  bool _startTutorial = false;

  bool get startTutorial => _startTutorial;

  void triggerTutorial() {
    _startTutorial = true;
    notifyListeners();
  }

  void resetTutorial() {
    _startTutorial = false;
    notifyListeners();
  }
}
