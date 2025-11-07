import 'package:flutter/material.dart';

class AudioController {
  String _currentAudioPath = "";

  void setCurrentAudioPath(String path) {
    _currentAudioPath = path;
  }

  String getCurrentAudioPath() {
    return _currentAudioPath;
  }

  void clear() {
    _currentAudioPath = "";
  }
}

class TutorialState extends ChangeNotifier {
  int _startTutorial = 0;

  int get startTutorial => _startTutorial;

  void triggerTutorial() {
    _startTutorial = 1;
    notifyListeners();
  }

  void resetTutorial() {
    _startTutorial = 0;
    notifyListeners();
  }

  void triggerChatBotTutorial(){
    _startTutorial = 2;
    notifyListeners();
  }
}
