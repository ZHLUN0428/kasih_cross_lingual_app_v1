import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:kasih_cross_lingual_app/update_assets_service.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:upgrader/upgrader.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart'; //頁面多語言
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:package_info_plus/package_info_plus.dart'; // Import this for getting app version
import 'diverse_flow.dart';

// Global variables to store version information
String currentVersion = '';
String latestVersion = '';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  // firebase 初始化
  WidgetsFlutterBinding.ensureInitialized();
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
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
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
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UpdateAssetsService()),
          ChangeNotifierProvider(create: (_) => inCardState()),
        ],
        child: MyApp(),
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _upgraderInitialized = false;
  bool _upgradeAlertShown = false; // Track if the update dialog has been shown
  Upgrader?
      upgrader; // Nullable Upgrader instance to avoid initialization error
  @override
  void initState() {
    super.initState();
    _initializeUpgrader();
    _getAppVersion();
  }

  Future<void> _initializeUpgrader() async {
    upgrader = Upgrader(); // Initialize upgrader

    try {
      await upgrader!.initialize(); // Wait for initialization to complete

      // Debugging version information
      debugPrint(
          'Current Installed Version: ${upgrader!.currentInstalledVersion}');
      debugPrint(
          'Latest Version from Store: ${upgrader!.currentAppStoreVersion}');

      setState(() {
        currentVersion = upgrader!.currentInstalledVersion ?? 'Unknown';
        latestVersion = upgrader!.currentAppStoreVersion ??
            '2.6.8'; // Fallback to manual version

        _upgraderInitialized = true; // Ensure the upgrader is initialized
      });

      // Only show the update dialog if it hasn't been shown before
      if (currentVersion != latestVersion && !_upgradeAlertShown) {
        debugPrint('Forcing upgrade dialog since versions differ.');
        upgrader!.debugDisplayAlways =
            true; // Force the upgrade dialog to always appear
      }

      if (upgrader!.shouldDisplayUpgrade() && !_upgradeAlertShown) {
        debugPrint("Upgrade will be displayed.");
      } else {
        debugPrint("No upgrade will be displayed.");
      }
    } catch (error) {
      debugPrint('Failed to initialize upgrader: $error');
    }
  }

  // Method to get current app version
  Future<void> _getAppVersion() async {
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        currentVersion = packageInfo.version; // Get installed app version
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
  Widget build(BuildContext context) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ));

    return ToastificationWrapper(
      child: MaterialApp(
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: Colors.red,
          primarySwatch: Colors.red,
        ),
        home: _buildHome(), // Call a method to build the correct home widget
      ),
    );
  }

  Widget _buildHome() {
    // If Upgrader is still initializing, show loading spinner
    if (!_upgraderInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    // If an upgrade is available and the alert hasn't been shown yet
    if (upgrader != null &&
        upgrader!.shouldDisplayUpgrade() &&
        !_upgradeAlertShown) {
      _upgradeAlertShown = true; // Mark the alert as shown
      return UpgradeAlert(
        dialogStyle: UpgradeDialogStyle.cupertino,
        showIgnore: false, // Disable the "Ignore" button
        showLater:
            true, // Allow "Later" option so the user can postpone, but it will show again next time
        canDismissDialog:
            false, // Prevent dismissing the dialog by tapping outside
        shouldPopScope: () =>
            false, // Prevent the back button from dismissing the dialog
        upgrader: upgrader!, // Provide the initialized Upgrader instance
        child: const DiverseHomeLogin(),
      );
    }

    // If no upgrade is available or alert has already been shown, show the main app screen
    return const DiverseHomeLogin();
  }
}

class MyCustomUpgraderMessages extends UpgraderMessages {
  @override
  String message(UpgraderMessage messageKey) {
    switch (messageKey) {
      case UpgraderMessage.body:
        // Inject current and latest version numbers into the translated message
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

  debugPrint(name.toString());
  debugPrint('log analytics event succeeded');
}

class inCardState extends ChangeNotifier {
  bool isInCardsLayout = false;

  void setInCardsLayout(bool value) {
    print("isInCardsLayout is being set to: $value"); // Debugging print
    isInCardsLayout = value;
    notifyListeners(); // Ensure listeners are notified
  }
}
