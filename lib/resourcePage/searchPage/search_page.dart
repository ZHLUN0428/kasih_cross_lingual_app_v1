import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Import compute
import 'package:easy_localization/easy_localization.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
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
  Timer? debounce;
  Set<String> highlightedPdfs = Set<String>(); // Track highlighted PDFs
  Map<String, bool> pdfHighlightStatus = {}; // Track the highlighting status of each PDF
  bool isHighlighting = false;

  @override
  void initState() {
    super.initState();
    _loadSearchHistory();
    PDFService.loadPdfs();
  }

  Future<void> _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    searchHistory = prefs.getStringList('searchHistory') ?? [];
    setState(() {});
  }

  Future<void> _saveSearchQuery(String query) async {
    final prefs = await SharedPreferences.getInstance();

    searchHistory.remove(query);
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

  void _highlightAndOpenPdf(String pdfPath, int pageIndex) async {
    setState(() {
      isHighlighting = true;
      selectedPdfPath = pdfPath;
      selectedPageIndex = pageIndex;
    });

    if (!highlightedPdfs.contains(pdfPath)) {
      await _highlightPdfAsync(pdfPath, currentQuery);
      highlightedPdfs.add(pdfPath); // Mark as highlighted
    }

    setState(() {
      isHighlighting = false;
    });
  }

  void _toggleMicColor() {
    setState(() {
      isMicPressed = !isMicPressed;
    });
  }

  void _search(String query) {
    if (query == currentQuery) {
      return;
    }

    // Reset state for new query
    setState(() {
      isLoading = true;
      showResults = true;
      searchResults.clear();
      highlightedPdfs.clear();
      currentQuery = query; // Set the current query for comparison in the next search
    });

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
          pdfHighlightStatus.clear(); // Clear previous highlight statuses
          for (var result in results) {
            pdfHighlightStatus[result['path']!] = false; // Set initial status to not highlighted
          }

          // Highlight PDFs asynchronously after the search results are set
          for (var result in results) {
            _highlightPdfAsync(result['path']!, query);
          }
        });
      },
      (loading) {
        setState(() {
          isLoading = loading;
        });
      },
    );
  }

  Future<void> _highlightPdfAsync(String pdfPath, String searchText) async {
    await compute(highlightPdf, [pdfPath, searchText]);
    highlightedPdfs.add(pdfPath); // Mark as highlighted
    setState(() {
      pdfHighlightStatus[pdfPath] = true; // Set highlight status to complete
    });
  }

  void _filterHistory(String query) {
    setState(() {
      filteredHistory = searchHistory.where((item) => item.contains(query)).toList();
      showResults = query == currentQuery && query.isNotEmpty;
    });
  }

  void _onSearchChanged(String query) {
    if (debounce?.isActive ?? false) debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 500), () {
      if (query.isNotEmpty) {
        _filterHistory(query);
      } else {
        setState(() {
          showSearchHistory = true;
          filteredHistory = [];
        });
      }
    });
  }

  @override
  void dispose() {
    debounce?.cancel();
    super.dispose();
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
                        _onSearchChanged(value);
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
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else
              Expanded(
                child: selectedPdfPath == null
                    ? showResults && searchController.text == currentQuery
                        ? _buildResultList(context, searchResults, _highlightAndOpenPdf)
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
                    : isHighlighting
                        ? Center(child: CircularProgressIndicator())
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

  Widget _buildResultList(BuildContext context, List<Map<String, String>> searchResults, Function(String, int) onTap) {
    return ListView.builder(
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final result = searchResults[index];
        return Column(
          children: [
            InkWell(
              onTap: () {
                onTap(result['path']!, int.tryParse(result['pageIndex'] ?? '0')!);
              },
              child: Stack(
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 16.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 1,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.0),
                      child: ColorFiltered(
                        colorFilter: const ColorFilter.mode(
                          Color.fromRGBO(206, 59, 59, 0.3),
                          BlendMode.srcOver,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(result['image']!),
                              fit: BoxFit.cover,
                            ),
                          ),
                          height: MediaQuery.of(context).size.height * 0.15,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Center(
                      child: Text(
                        result['title']!,
                        style: TextStyle(
                          fontSize: 24 / MediaQuery.of(context).textScaleFactor,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// Top-Level Highlighting Function

Future<void> highlightPdf(List<String> args) async {
  final String pdfPath = args[0];
  final String searchText = args[1];

  final highlightStartTime = DateTime.now();

  // Load PDF from the file system
  final File file = File(pdfPath);
  final bytes = await file.readAsBytes();
  PdfDocument document = PdfDocument(inputBytes: bytes);

  // Extract text and find the search text positions
  PdfTextExtractor extractor = PdfTextExtractor(document);
  List<MatchedItem> findResult = extractor.findText([searchText]);

  // Highlight the found text in the PDF
  if (findResult.isNotEmpty) {
    for (MatchedItem item in findResult) {
      PdfPage page = document.pages[item.pageIndex];
      page.graphics.save();
      page.graphics.setTransparency(0.5);
      page.graphics.drawRectangle(bounds: item.bounds, brush: PdfBrushes.yellow);
      page.graphics.restore();
    }

    // Save the updated PDF
    List<int> updatedBytes = await document.save();
    await file.writeAsBytes(updatedBytes);
    document.dispose();
    print("PDF updated with highlights at path: $pdfPath");
  } else {
    print("No text found to highlight in the PDF.");
  }

  final highlightEndTime = DateTime.now();
  print('Highlighting text for $pdfPath took ${highlightEndTime.difference(highlightStartTime).inMilliseconds} ms');
}
