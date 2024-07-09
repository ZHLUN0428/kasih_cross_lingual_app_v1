import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/search_result.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/services/pdf_services.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/services/search_services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../controls/control_page_and_auth.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key, required this.currentPage}) : super(key: key);

  final IndexControl currentPage;
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool isMicPressed = false;
  bool isLoading = false;
  String? selectedPdfPath;
  int? selectedPageIndex;
  int? currentPage = 0;
  int? totalPage;
  List<Map<String, String>> searchResults = [];
  List<String> searchHistory = [];
  bool showSearchHistory = true;
  String currentQuery = '';
  bool showResults = false;
  List<String> filteredHistory = [];

  @override
  void initState() {
    super.initState();
    _loadSearchHistory();
    PDFService.loadPdfs();
  }

  Future<void> _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    searchHistory = prefs.getStringList('searchHistory') ?? [];
    setState(() {
      // No need to reverse the list here
    });
  }

  Future<void> _saveSearchQuery(String query) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Remove existing instance if present
    searchHistory.remove(query);
    
    // Add to the beginning of the list
    searchHistory.insert(0, query);

    await prefs.setStringList('searchHistory', searchHistory);
    setState(() {
      showSearchHistory = false;
      currentQuery = query;
    });
  }

  Future<void> _deleteSearchQuery(String query) async {
    final prefs = await SharedPreferences.getInstance();
    searchHistory.remove(query);
    await prefs.setStringList('searchHistory', searchHistory);
    setState(() {});
  }

  void _toggleMicColor() {
    setState(() {
      isMicPressed = !isMicPressed;
    });
  }

  void _search(String query) {
    if (query == currentQuery) {
      return; // If the query is the same as the current query, do not search again
    }

    setState(() {
      isLoading = true;
      showResults = true;
    });

    // Dismiss the keyboard
    FocusScope.of(context).unfocus();

    SearchService.searchInPdfs(
      context,
      query,
      _saveSearchQuery,
      (results) {
        setState(() {
          searchResults = results;
          isLoading = false;
          showSearchHistory = false;
          currentQuery = query;
        });
      },
      (loading) {
        setState(() {
          isLoading = loading;
        });
      },
    );
  }

  void _filterHistory(String query) {
    setState(() {
      filteredHistory = searchHistory.where((item) => item.contains(query)).toList();
      showResults = query == currentQuery && query.isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            if (selectedPdfPath == null) ...[
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: TextField(
                      controller: searchController,
                      focusNode: _focusNode,
                      decoration: InputDecoration(
                        hintText: 'RES_SEARCH_SEARCH'.tr(),
                        hintStyle: TextStyle(color: Colors.grey[600]),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10.0),
                      ),
                      style: TextStyle(color: Colors.black),
                      onChanged: (value) {
                        setState(() {
                          showSearchHistory = value.isEmpty;
                          if (value.isNotEmpty) {
                            _filterHistory(value);
                          } else {
                            filteredHistory = [];
                          }
                          showResults = value == currentQuery && value.isNotEmpty;
                        });
                      },
                      onSubmitted: (value) => _search(value),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(Icons.mic, color: isMicPressed ? Colors.red : Colors.grey[600]),
                  onPressed: _toggleMicColor,
                ),
              ),
            ],
          ],
        ),
        backgroundColor: Colors.red,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (selectedPdfPath != null) {
              setState(() {
                selectedPdfPath = null;
                selectedPageIndex = null;
              });
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (isLoading)
              Expanded(
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else
              Expanded(
                child: selectedPdfPath == null
                    ? showResults && searchController.text == currentQuery
                        ? SearchResults.buildResultList(
                            context, searchResults, (path, pageIndex) {
                              setState(() {
                                selectedPdfPath = path;
                                selectedPageIndex = pageIndex;
                              });
                            })
                        : showSearchHistory || searchController.text.isNotEmpty
                            ? SearchResults.buildSearchHistory(
                                context,
                                searchController.text.isNotEmpty ? filteredHistory : searchHistory,
                                (query) {
                                  searchController.text = query;
                                  _search(query);
                                },
                                (query) {
                                  _deleteSearchQuery(query);
                                },
                              )
                            : Center(child: Text('No results to display'))
                    : SearchResults.buildPdfViewer(
                        context,
                        selectedPdfPath!,
                        selectedPageIndex ?? 0,
                        (page, total) {
                          setState(() {
                            currentPage = page;
                            totalPage = total;
                          });
                        },
                        currentPage!,
                        totalPage ?? 0,
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
