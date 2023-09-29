import 'package:flutter/material.dart';

// 這個物件用來控制要到哪裡以及頁面的長寬高
class IndexControl {
  // currentIndex 只能給主頁使用
  int currentIndex;
  VoidCallback refresh;
  bool isBackward;

  int bodyPageIndex = 0;
  List<Widget> widgetStack = [];

  IndexControl(this.currentIndex, this.refresh, this.isBackward);

  int getCurrentPage() {
    return currentIndex;
  }

  void setPage(int dest) {
    currentIndex = dest;
    refresh();
  }

  // 這個 function 是為了要讓上方有個小箭頭，
  // void pagePush() // TODO 這邊留給之後如果要搞 推到另外一頁的時候，這邊會更新 local stack
  void pagePush(Widget pushItem) {
    isBackward = true;
    bodyPageIndex += 1;
    widgetStack.add(pushItem);
    print(bodyPageIndex);
    refresh();
  }

  void pagePop() {
    int willPop = bodyPageIndex - 1;
    print(willPop);
    if (willPop <= 0) {
      isBackward = false;
      bodyPageIndex = 0;
      widgetStack = [];
    } else {
      bodyPageIndex = willPop;
    }
    if (widgetStack.isNotEmpty) {
      widgetStack.removeLast();
    }
    refresh();
  }

  Widget getCurrentWidget() {
    return widgetStack[bodyPageIndex - 1];
  }
}
