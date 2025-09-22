import 'package:flutter/foundation.dart';

class inCardState extends ChangeNotifier {
  bool isInCardsLayout = false;

  void setInCardsLayout(bool value) {
    Future.microtask(() {
      isInCardsLayout = value;
      notifyListeners();
    });
  }
}
