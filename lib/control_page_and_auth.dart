import 'package:firebase_auth/firebase_auth.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/translation_record.dart';
import 'package:path/path.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// 這個物件用來控制要到哪裡以及頁面的長寬高
class IndexControl {
  // currentIndex 只能給主頁使用
  int currentIndex;
  VoidCallback refresh;
  bool isBackward;
  BuildContext context;

  // 用來記錄 pushed 進去的東西以及現在需要回傳的東西
  List<Widget> widgetStack = [];

  List<TranslationRecord> translationHistory = [];
  List<bool> staricon = [];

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

  void pushTranslationHistory(history){
    translationHistory.add(history);
  }

  void pushStarIcon(icon){
    staricon.add(icon);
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
  // widget.(IndexControl).pagePush(
  //                                context.widget, # 當前的物件
  //                                Widget               )
  bool canPop() {
    return widgetStack.isEmpty;
  }

  void setLanguage(String value) {
    context.setLocale(Locale(value));
    refresh();
  }
}

class Auth {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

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

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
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
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text("以三為多、懂嗎？"),
        content: const Image(
          image: AssetImage("assets/backgrounds/Alert_easteregg.jpg"),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              // 在这里可以添加对话框中按钮的逻辑
              Navigator.of(context).pop();
            },
            child: const Text("懂了！"),
          ),
        ],
      );
    },
  );
}