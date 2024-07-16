import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/services/highlight_services.dart';

Future<void> loadSearchHistory(Function(List<String>) callback) async {
  final prefs = await SharedPreferences.getInstance();
  final searchHistory = prefs.getStringList('searchHistory') ?? [];
  callback(searchHistory);
}

Future<void> saveSearchQuery(String query, Function(List<String>) callback) async {
  final prefs = await SharedPreferences.getInstance();
  final searchHistory = prefs.getStringList('searchHistory') ?? [];
  
  searchHistory.remove(query);
  searchHistory.insert(0, query);

  await prefs.setStringList('searchHistory', searchHistory);
  callback(searchHistory);
}

Future<void> deleteSearchQuery(String query, Function(List<String>) callback) async {
  final prefs = await SharedPreferences.getInstance();
  final searchHistory = prefs.getStringList('searchHistory') ?? [];
  
  searchHistory.remove(query);
  await prefs.setStringList('searchHistory', searchHistory);
  callback(searchHistory);
}

Future<void> highlightAndOpenPdf(
    String pdfPath,
    int pageIndex,
    String currentQuery,
    Set<String> highlightedPdfs,
    Map<String, bool> pdfHighlightStatus,
    Function(bool) setHighlighting,
    Function() onHighlightComplete) async {
  setHighlighting(true);

  if (!highlightedPdfs.contains(pdfPath)) {
    await HighlightService.highlightPdfAsync(pdfPath, currentQuery, pageIndex, highlightedPdfs, pdfHighlightStatus);
    highlightedPdfs.add(pdfPath);
  }

  setHighlighting(false);
  onHighlightComplete();
}

void filterHistory(String query, List<String> searchHistory, Function(List<String>) callback) {
  final filteredHistory = searchHistory.where((item) => item.contains(query)).toList();
  callback(filteredHistory);
}

void onSearchChanged(String query, Timer? debounce, Function(String) filterHistoryCallback, Function() setShowSearchHistory) {
  if (debounce?.isActive ?? false) debounce?.cancel();
  debounce = Timer(const Duration(milliseconds: 500), () {
    if (query.isNotEmpty) {
      filterHistoryCallback(query);
    } else {
      setShowSearchHistory();
    }
  });
}






