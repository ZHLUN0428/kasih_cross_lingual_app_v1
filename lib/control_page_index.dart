import 'package:flutter/material.dart';

// 這個物件用來控制要到哪裡
class IndexControl {
  int currentIndex;
  VoidCallback refresh;

  IndexControl(this.currentIndex, this.refresh);

  int getCurrentPage() {
    return currentIndex;
  }

  void setPage(int dest){
    currentIndex = dest;
    refresh();
  }

}