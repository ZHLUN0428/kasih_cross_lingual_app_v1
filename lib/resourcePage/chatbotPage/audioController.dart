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
