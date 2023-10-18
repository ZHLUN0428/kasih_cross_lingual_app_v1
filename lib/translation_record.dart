class TranslationRecord {
  final String input;
  String translatedText;
  final String sourceLanguage;
  final String targetLanguage;
  bool isStarred;

  TranslationRecord({
    required this.input,
    required this.translatedText,
    required this.sourceLanguage,
    required this.targetLanguage,
    this.isStarred = false,
  });
}