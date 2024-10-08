import 'dart:io';

import 'package:flutter/material.dart';
// firebase
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
// 文字翻譯
import 'package:easy_localization/easy_localization.dart';

// 這個物件用來控制要到哪裡以及頁面的長寬高
class IndexControl {
  // currentIndex 只能給主頁使用
  int currentIndex;
  VoidCallback refresh;
  bool isBackward;
  BuildContext context;
  String b64String = "";

  //ToDo
  //取使用者當前語言
  static String languageTag = "zh";

  // 用來記錄 firebase 的使用量
  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver observer =
      FirebaseAnalyticsObserver(analytics: analytics);

  // 用來記錄 pushed 進去的東西以及現在需要回傳的東西
  List<Widget> widgetStack = [];

  Widget poppedWiget = const Placeholder(); // 需要有 init 值，所以放 placeholder
  // 建構式
  IndexControl(
    this.currentIndex,
    this.refresh,
    this.isBackward,
    this.context,
  );

  int getCurrentPage() {
    return currentIndex;
  }

  void setPage(int dest) {
    // setPage 會呼叫是因為在首頁需要切換頁面
    // 此時可以決定是否需要刷掉存放在其中的 stack
    // 目前對方想要切換頁面的時候把這個 stack 洗掉
    // 所以只需要在這個地方把 stack 內存清掉即可

    isBackward = false;
    widgetStack = [];

    // 把目前 index 回傳回去
    currentIndex = dest;
    refresh();
  }

  // 這個 function 是為了要讓上方有個小箭頭
  // 並且模擬 Navigator.push/pop 的行為
  // 為了得到更高的效能，在這邊使用更新父 wiget 的方法
  // 以下為 push 功能
  void pagePush(Widget pushItem, Widget newItem) {
    // 首先 push 功能是要把前一個 context 推進內存裡
    // 所以需要一個 newItem 來協助這個 IndexControl 來
    // 紀錄 body 需要甚麼物件
    // 當 push 的時候，可以直接把 isBackward 設定為 true
    // 因為裡面一定會有東西
    isBackward = true;

    // 推入 stack 中
    widgetStack.add(pushItem);
    debugPrint("type of widget");
    debugPrint(pushItem.runtimeType.toString());
    // 紀錄使用的 widget
    _sendAnalyticsEvent(newItem.toString());
    // 把新的頁面附值給回傳的目標
    poppedWiget = newItem;
    refresh();
  }

  // pop 這個功能比較複雜一些，我們要先去看 stack 裡面是否有東西
  // 再來，為了避免朝狀迴圈，讓後續的 isempty 判斷式總是會做
  void pagePop() {
    // 首先檢查 stack 裡面是否不為空
    if (widgetStack.isNotEmpty) {
      // 不為空的話附值
      poppedWiget = widgetStack.removeLast();
    }
    // 重新檢查是否為空，因為前面已經先把最後一個元件給刪除了
    // 現在要偵測刪除之後是否為空
    if (widgetStack.isEmpty) {
      isBackward = false;
    }
    refresh();
  }

  Widget getCurrentWidget() {
    // 由於 stack 中是否有東西完全都由上面的 pop 跟 push 決定
    // 而且 poppedWidget 永遠會是最新的物件，這邊只需要回傳即可
    return poppedWiget;
  }

  // 使用方法：
  // 首先如果要在某一個頁面 push 的話
  // by Nelson: 要加在 onclick function 喔 ～ <3
  // widget.(IndexControl).pagePush(
  //                                context.widget, # 當前的物件
  //                                Widget               )
  bool canPop() {
    return widgetStack.isNotEmpty;
  }

  void runToCertainPage(Widget? pushItem, Widget? newItem, int pageNo) {
    currentIndex = pageNo;

    // If no widget is passed, simply navigate to the page
    if (pushItem == null || newItem == null) {
      debugPrint('Navigated to page $pageNo');
      _sendAnalyticsEvent('Page $pageNo');
      return; // Exit without pushing any widget
    }

    // Original logic to push the widget if both pushItem and newItem are provided
    debugPrint(pushItem.toString());
    // 因為邏輯是當 0 的時候會直接回傳 currentIndex 的目錄
    // 我不想去改上面的邏輯，所以先放一個東西進去
    pagePush(const Placeholder(), const Placeholder());
    _sendAnalyticsEvent(newItem.toString());
    pagePush(pushItem, newItem);
  }

// 因為所有 page 都會使用 currentPageControl，所以用這個 class 記錄下語音
  String getB64String() {
    return b64String;
  }

  void setB64String(String inputString) {
    b64String = inputString;
  }

  void setLanguage(String value) {
    context.setLocale(Locale(value));
    refresh();
  }

  String currentLanguage(String value) {
    languageTag = value;
    return languageTag;
  }

  Future<void> _sendAnalyticsEvent(String event) async {
    await analytics.logEvent(
      name: 'screenID',
      parameters: <String, dynamic>{
        'firebase_screen_id': event,
      },
    );

    debugPrint('logEvent succeeded');
  }

  Future<void> sendAnalyticTranslation(String event) async {
    await analytics.logEvent(
      name: 'translate',
      parameters: <String, dynamic>{
        'translation_id': event,
      },
    );
    debugPrint(event.toString());
    debugPrint('log translation event succeeded');
  }
}

class Auth {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  User? get currentUser => _firebaseAuth.currentUser;
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.signInWithEmailAndPassword(
        email: email, password: password);
  }

  Future<void> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.createUserWithEmailAndPassword(
        email: email, password: password);
  }

  Future<void> deleteUserAccount() async {
    try {
      await FirebaseAuth.instance.currentUser!.delete();
    } on FirebaseAuthException catch (e) {
      debugPrint(e.toString());
    } catch (e) {
      debugPrint(e.toString());
      // Handle general exception
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}

Future<void> deleteThisTranslationAlert(BuildContext context) async {
  // 可以 input 啥東東，或回傳啥東東
  return showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text("ALERT_DELETE_TRANSLATION".tr()),
        content: Text("ALERT_DELETE_TRANSLATION_CONTENT".tr()),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              // 在这里可以添加对话框中按钮的逻辑
              Navigator.of(context).pop();
            },
            child: Text("ALERT_CANCEL".tr()),
          ),
          TextButton(
            onPressed: () {
              // 在这里可以添加对话框中按钮的逻辑
              Navigator.of(context).pop();
            },
            child: Text("ALERT_DELETE".tr()),
          ),
        ],
      );
    },
  );
}

Future<void> easterEgg(BuildContext context) async {
  // 可以 input 啥東東，或回傳啥東東
  return showDialog<void>(
    context: context,
    barrierDismissible: false, // 阻止点击外部关闭对话框

    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text("以三為多、懂嗎？"),
        content: const Image(
          image: AssetImage("assets/backgrounds/Alert_easteregg.jpg"),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              exit(0);
            },
            child: const Text("不懂"),
          ),
          TextButton(
            onPressed: () {
              // 在这里可以添加对话框中按钮的逻辑
              Navigator.of(context).pop();
            },
            child: const Text("懂了！"),
          )
        ],
      );
    },
  );
}
