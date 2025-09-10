class Answer {
  // Private type (_var)
  String _type; // text 或 video
  String _data;
  String _videoUrl;

  Answer({required String type, required String data, required String videoUrl})
      : _type = type,
        _data = data,
        _videoUrl = videoUrl;

  String get answerType => _type;
  String get answerData => _data;
  String get answerVideoUrl => _videoUrl;

  set type(String newType) => _type = newType;
  set data(String newData) => _data = newData;
  set videoUrl(String newVideoUrl) => _videoUrl = newVideoUrl;
}