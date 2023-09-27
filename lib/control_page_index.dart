import 'package:flutter/material.dart';

// 這個物件用來控制要到哪裡以及頁面的長寬高
class IndexControl {
  int currentIndex;
  VoidCallback refresh;
  bool isBackward;

  IndexControl(this.currentIndex, this.refresh, this.isBackward);

  int getCurrentPage() {
    return currentIndex;
  }

  void setPage(int dest) {
    currentIndex = dest;
    refresh();
  }
  // void pagePush() // TODO 這邊留給之後如果要搞 推到另外一頁的時候，這邊會更新 local stack
}
