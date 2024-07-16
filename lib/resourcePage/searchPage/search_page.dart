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
  const SearchPage({super.key, required this.currentPage});

  final IndexControl currentPage;
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ValueNotifier<bool> isLoadingNotifier = ValueNotifier<bool>(false);
  bool isMicPressed = false;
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
  Set<String> highlightedPdfs = Set<String>();
  Map<String, bool> pdfHighlightStatus = {};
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
      highlightedPdfs.add(pdfPath);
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

    setState(() {
      isLoadingNotifier.value = true;
      showResults = true;
      searchResults.clear();
      highlightedPdfs.clear();
      currentQuery = query;
    });

    FocusScope.of(context).unfocus();

    SearchService.searchInPdfs(
      context,
      query,
      _saveSearchQuery,
      (results) {
        searchResults = results;
        isLoadingNotifier.value = false;
        showSearchHistory = false;
        pdfHighlightStatus.clear();
        for (var result in results) {
          pdfHighlightStatus[result['path']!] = false;
        }
        for (var result in results) {
          _highlightPdfAsync(result['path']!, query);
        }
        setState(() {});
      },
      (loading) {
        isLoadingNotifier.value = loading;
      },
    );
  }

  Future<void> _highlightPdfAsync(String pdfPath, String searchText) async {
    await compute(highlightPdf, [pdfPath, searchText]);
    highlightedPdfs.add(pdfPath);
    pdfHighlightStatus[pdfPath] = true;
    setState(() {});
  }

  void _filterHistory(String query) {
    setState(() {
      filteredHistory =
          searchHistory.where((item) => item.contains(query)).toList();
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
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 10.0),
                      ),
                      style: const TextStyle(color: Colors.black),
                      onChanged: (value) {
                        _onSearchChanged(value);
                        setState(() {
                          showSearchHistory = value.isEmpty;
                          if (value.isNotEmpty) {
                            _filterHistory(value);
                          } else {
                            filteredHistory = [];
                          }
                          showResults =
                              value == currentQuery && value.isNotEmpty;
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
                  icon: Icon(Icons.mic,
                      color: isMicPressed ? Colors.red : Colors.grey[600]),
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
            Expanded(
              child: Stack(
                children: [
                  selectedPdfPath == null
                      ? showResults && searchController.text == currentQuery
                          ? _buildResultList(
                              context, searchResults, _highlightAndOpenPdf)
                          : showSearchHistory ||
                                  searchController.text.isNotEmpty
                              ? SearchResults.buildSearchHistory(
                                  context,
                                  searchController.text.isNotEmpty
                                      ? filteredHistory
                                      : searchHistory,
                                  (query) {
                                    searchController.text = query;
                                    _search(query);
                                  },
                                  (query) {
                                    _deleteSearchQuery(query);
                                  },
                                )
                              : const Center(
                                  child: Text('No results to display'))
                      : isHighlighting
                          ? Center(child: SimpleLoadingIndicator())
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
                  ValueListenableBuilder<bool>(
                    valueListenable: isLoadingNotifier,
                    builder: (context, isLoading, child) {
                      return isLoading
                          ? Center(child: SimpleLoadingIndicator())
                          : const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultList(BuildContext context,
      List<Map<String, String>> searchResults, Function(String, int) onTap) {
    return ListView.builder(
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final result = searchResults[index];
        return Column(
          children: [
            InkWell(
              onTap: () {
                onTap(
                    result['path']!, int.tryParse(result['pageIndex'] ?? '0')!);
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

class SimpleLoadingIndicator extends StatefulWidget {
  @override
  _SimpleLoadingIndicatorState createState() => _SimpleLoadingIndicatorState();
}

class _SimpleLoadingIndicatorState extends State<SimpleLoadingIndicator> {
  Timer? _timer;
  int _dotCount = 1;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      setState(() {
        _dotCount = (_dotCount % 3) + 1;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.75),
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Text(
          '${'RES_LOADING'.tr()}${'.' * _dotCount}',
          style: const TextStyle(
            fontSize: 24.0,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

Future<void> highlightPdf(List<String> args) async {
  final String pdfPath = args[0];
  final String searchText = args[1];

  final highlightStartTime = DateTime.now();

  // Measure the time to load the PDF
  final loadStartTime = DateTime.now();
  final File file = File(pdfPath);
  final Uint8List bytes = await file.readAsBytes();

  PdfDocument document = PdfDocument(inputBytes: bytes);
  final loadEndTime = DateTime.now();
  print(
      'Loading PDF took ${loadEndTime.difference(loadStartTime).inMilliseconds} ms');

  // Number of pages
  final pageCount = document.pages.count;

  // Define the batch size
  const batchSize = 300;

  // Create a list to hold the results
  List<MatchedItem> allFindResults = [];

  // Function to process a batch of pages
  Future<List<MatchedItem>> processBatch(int startPage, int endPage) async {
    List<MatchedItem> findResult = [];
    for (int i = startPage; i < endPage; i++) {
      PdfTextExtractor extractor = PdfTextExtractor(document);
      findResult.addAll(
          extractor.findText([searchText], startPageIndex: i, endPageIndex: i));
    }
    return findResult;
  }

  // Measure the time to extract text
  final extractStartTime = DateTime.now();
  // Create a list of futures to process pages in batches
  List<Future<List<MatchedItem>>> batchFutures = [];
  for (int i = 0; i < pageCount; i += batchSize) {
    final endPage = (i + batchSize > pageCount) ? pageCount : i + batchSize;
    batchFutures.add(processBatch(i, endPage));
  }

  // Wait for all batches to complete
  List<List<MatchedItem>> batchResults = await Future.wait(batchFutures);

  // Combine results from all batches
  for (var batchResult in batchResults) {
    allFindResults.addAll(batchResult);
  }
  final extractEndTime = DateTime.now();
  print(
      'Extracting text took ${extractEndTime.difference(extractStartTime).inMilliseconds} ms');

  // Measure the time to highlight text
  final highlightStartTimeHighlight = DateTime.now();
  for (var item in allFindResults) {
    PdfPage page = document.pages[item.pageIndex];
    page.graphics.save();
    page.graphics.setTransparency(0.5);
    page.graphics.drawRectangle(bounds: item.bounds, brush: PdfBrushes.yellow);
    page.graphics.restore();
  }
  final highlightEndTimeHighlight = DateTime.now();
  print(
      'Highlighting text took ${highlightEndTimeHighlight.difference(highlightStartTimeHighlight).inMilliseconds} ms');

  // Measure the time to save the PDF
  final saveStartTime = DateTime.now();
  List<int> updatedBytes = await document.save();
  await file.writeAsBytes(updatedBytes);
  document.dispose();
  final saveEndTime = DateTime.now();
  print(
      'Saving PDF took ${saveEndTime.difference(saveStartTime).inMilliseconds} ms');

  final highlightEndTime = DateTime.now();
  print(
      'Total highlighting process for $pdfPath took ${highlightEndTime.difference(highlightStartTime).inMilliseconds} ms');
}
