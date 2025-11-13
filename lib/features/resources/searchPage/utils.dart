import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> loadSearchHistory(Function(List<String>) callback) async {
  final prefs = await SharedPreferences.getInstance();
  final searchHistory = prefs.getStringList('searchHistory') ?? [];
  callback(searchHistory);
}

void onSearchChanged(String query, Timer? debounce,
    Function(String) filterHistoryCallback, Function() setShowSearchHistory) {
  if (debounce?.isActive ?? false) debounce?.cancel();
  debounce = Timer(const Duration(milliseconds: 500), () {
    if (query.isNotEmpty) {
      filterHistoryCallback(query);
    } else {
      setShowSearchHistory();
    }
  });
}
