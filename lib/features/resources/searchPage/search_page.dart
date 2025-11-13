import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:kasih_cross_lingual_app/functions/play_language_voice.dart';
import 'package:kasih_cross_lingual_app/functions/recording_wave.dart';
import 'package:kasih_cross_lingual_app/functions/server_timeout_dialog.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/card_function.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/sentencePage/cards/card_function.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/filter_modal.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/search_result.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/services/pdf_services.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/services/search_services.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/services/highlight_services.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/utils.dart';
import 'package:kasih_cross_lingual_app/translationPage/mi2sApis/http_stt.dart';
import 'package:kasih_cross_lingual_app/translationPage/mi2sApis/server.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import '../../controls/control_page_and_auth.dart';
import 'package:kasih_cross_lingual_app/controls/control_audio_transHistory.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_spinkit/flutter_spinkit.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({
    Key? key,
    required this.currentPage,
    required this.bottomNavigationBar,
  }) : super(key: key);

  final IndexControl currentPage;
  final NavigationBar bottomNavigationBar; // Accept the NavigationBar here

  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ValueNotifier<bool> isLoadingNotifier = ValueNotifier<bool>(false);
  Set<String> selectedFilters = {
    'Daily',
    'Dementia',
    'Wound',
    'Phrases',
    'Sentences'
  };
  Set<String> currentFilters = {
    'Daily',
    'Dementia',
    'Wound',
    'Phrases',
    'Sentences'
  };
  bool isMicPressed = false;
  String? selectedPdfPath; //Pdf path for viewing pdf
  int? selectedPageIndex;
  int? totalPage;
  List<Map<String, dynamic>> searchResults = [];
  List<Map<String, dynamic>> cardResults = [];
  List<String> searchHistory = [];
  bool showSearchHistory = true;
  String currentQuery = ''; //SearchBar Value
  bool showResults = false;
  List<String> filteredHistory = [];
  Timer? debounce;
  Set<String> highlightedPdfs = Set<String>();
  Map<String, bool> pdfHighlightStatus = {};
  bool isHighlighting = false;
  final record = Record();
  int recordNumber = 0;
  bool isResultListDisabled = false;
  AudioEncoder encoder = AudioEncoder.wav;
  bool isRecord = false; //當前是否正在錄音
  late AudioPlayRecordController audioController; //Audio Saver
  final TranslationRecordControl translationControl =
      TranslationRecordControl(); //STT
  late var _currentLanguageSelection; //Current language
  List<dynamic> pagesWithHighlight = [];
  @override
  void initState() {
    super.initState();
    loadSearchHistory((List<String> history) {
      setState(() {
        searchHistory = history;
      });
    });
    audioController = AudioPlayRecordController(refresh);
    PDFService.loadPdfs();

    // Automatically open the keyboard when the page is loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  void refresh() {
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
    if (searchController.text.isNotEmpty) {
      _filterHistory(searchController.text);
    }
    setState(() {});
  }

  Future<void> waitHighlight(String pdfPath) async {
    while (!highlightedPdfs.contains(pdfPath)) {
      await Future.delayed(const Duration(
          milliseconds: 100)); // Wait 100ms before checking again
    }
    return;
  }

  void _checkPdfExist(String pdfPath, int pageIndex,
      List<dynamic> newPagesWithHighlight) async {
    setState(() {
      isHighlighting = true;
      selectedPdfPath = pdfPath;
      selectedPageIndex = pageIndex;
      pagesWithHighlight = List.from(newPagesWithHighlight);
    });
    if (!highlightedPdfs.contains(pdfPath)) {
      await waitHighlight(pdfPath);
    }
    setState(() {
      isHighlighting = false;
    });
  }

  void buildCard() {}

  //Handle STT and state update when recording
  void _toggleMic() async {
    setState(() {
      isMicPressed = !isMicPressed;
    });
    if (!isRecord) {
      // Start recording
      setState(() {
        isRecord = true;
        isResultListDisabled = true;
      });

      bool? hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        Vibration.vibrate(duration: 10, amplitude: 255);
      }

      if (await record.hasPermission()) {
        Directory tempDir = await getTemporaryDirectory();
        audioController.setAudioPath('${tempDir.path}/record$recordNumber.wav');
        recordNumber++;

        await record.start(
          numChannels: 1,
          path: audioController.getCurrentAudioPath(),
          encoder: encoder,
          bitRate: 128000,
          samplingRate: 16000,
        );
        setState(() {
          isRecord = true;
        });
      }
    } else {
      // Stop recording and process
      setState(() {
        isRecord = false;
      });

      bool? hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        Vibration.vibrate(duration: 10, amplitude: 255);
      }
      await record.stop();
      setState(() {
        isLoadingNotifier.value = true;
        isResultListDisabled = false;
      });
      var fileBytes =
          await File(audioController.getCurrentAudioPath()).readAsBytes();
      audioController.setBase64String(base64Encode(fileBytes));
      isRecord = false;
      audioController.setfromLanguage(_currentLanguageSelection);
      audioController.setToLanguage(_currentLanguageSelection);

      var value = await speech2text(
        audioController.base64String,
        _currentLanguageSelection,
        context,
      );
      setState(() {
        isResultListDisabled = false;
        isLoadingNotifier.value = false;
      });
      if (value.isNotEmpty && value != '<{silent}>') {
        setState(() {
          searchController.text = value
              .toLowerCase()
              .replaceAll('.', '')
              .replaceAll('!', '')
              .replaceAll('?', '');

          searchResults = [];
        });
        // Automatically focus the search bar and open the keyboard
        FocusScope.of(context).requestFocus(_focusNode);
        _search(searchController.text);
        showResults = true;
        // Check if search results are empty and show an alert
      } else {
        setState(() {
          if (searchResults.isNotEmpty) {
            showResults = true;
          } else {
            showSearchHistory = true;
          }
        });
        return;
      }
    }
  }

  void _showEmptyResultAlert() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.red[50], // Light reddish background color
          title: Text(
            'RES_SEARCH_STT_FAIL_TITLE'.tr(),
            style: const TextStyle(color: Colors.red), // Reddish title text
          ),
          content: Scrollbar(
            child: SingleChildScrollView(
              child: Text(
                "RES_SEARCH_STT_FAIL_BODY".tr(),
                style: TextStyle(color: Colors.red), // Reddish content text
              ),
              physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics()),
            ),
          ),
          actions: [
            TextButton(
              child: Text(
                'RES_SEARCH_NOT_FOUND_CLOSE'.tr(),
                style: TextStyle(color: Colors.red), // Reddish button text
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            )
          ],
        );
      },
    );
  }

  Future<File> loadPdfFromAssets(String assetPath, String filename) async {
    try {
      // Load the PDF from assets
      final ByteData data = await rootBundle.load(assetPath);

      // Get the temporary directory
      final Directory tempDir = await getTemporaryDirectory();
      final File tempFile = File('${tempDir.path}/$filename');

      // Write the file to the temporary directory
      await tempFile.writeAsBytes(data.buffer.asUint8List(), flush: true);

      return tempFile;
    } catch (e) {
      throw Exception("Error loading asset: $e");
    }
  }

  void _search(String query) async {
    if (query == "") {
      SearchService.showResult(context, 'RES_SEARCH_NO_TEXT'.tr());
      return;
    }
    if (selectedFilters.isEmpty) {
      SearchService.showResult(context, 'RES_SEARCH_NO_FILTER'.tr());
      return;
    }
    if (query == currentQuery && currentFilters == selectedFilters) {
      return;
    }
    await _saveSearchQuery(query);
    setState(() {
      isLoadingNotifier.value = true;
      showResults = true;
      searchResults.clear();
      highlightedPdfs.clear();
      currentQuery = query;
      currentFilters = selectedFilters;
    });
    List<Map<String, String>> searchPhrasesCardResult = [];
    List<Map<String, String>> searchSentencesCardResult = [];
    FocusScope.of(context).unfocus();
    if (currentFilters.contains('Phrases')) {
      searchPhrasesCardResult = await findPhrasesCard(query);
    }
    if (currentFilters.contains('Sentences')) {
      searchSentencesCardResult = await findSentencesCard(query);
    }
    try {
      // Ensure the PDF files are loaded from assets
      await PDFService.loadPdfs();

      const String backendUrl = PDF_SEARCH_SERVER;
      final response = await http
          .post(
        Uri.parse(backendUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(
            {'keyword': query, 'selected_pdf': currentFilters.toList()}),
      )
          .timeout(const Duration(seconds: TIMEOUT_DURATION), onTimeout: () {
        return http.Response("Request Time Out", 404);
      });

      if (response.statusCode == 200) {
        currentQuery = query;
        final highlightData =
            json.decode(response.body) as Map<String, dynamic>;
        if (highlightData['message'] == 'Not Found') {
          highlightData.clear();
        }
        List<Map<String, dynamic>> searchResults = [];
        for (var entry in highlightData.entries) {
          String pdfFile = entry.key;
          String title = '';
          String image = '';
          String pdfPath = '';
          File tempPdfFile;
          // Check the name of each entry and assign title, image, and pdfPath accordingly
          if (pdfFile.contains('daily_care')) {
            title = "RES_CARE_SKILLS".tr();
            image = "assets/backgrounds/general_caring.png";
            tempPdfFile = await loadPdfFromAssets(
                'assets/resource/daily_care.pdf', 'daily_care_temp.pdf');
            pdfPath = tempPdfFile.path; // Path to the temporary PDF
          } else if (pdfFile.contains('dementia_care_zh')) {
            title = "RES_CARE_DEMENPATIENTS".tr();
            image = "assets/backgrounds/taking_care.png";
            tempPdfFile = await loadPdfFromAssets(
                'assets/resource/dementia_care_zh.pdf',
                'dementia_care_zh_temp.pdf');
            pdfPath = tempPdfFile.path; // Path to the temporary PDF
          } else if (pdfFile.contains('dementia_care')) {
            title = "RES_CARE_DEMENPATIENTS".tr();
            image = "assets/backgrounds/taking_care.png";
            tempPdfFile = await loadPdfFromAssets(
                'assets/resource/dementia_care.pdf', 'dementia_care_temp.pdf');
            pdfPath = tempPdfFile.path; // Path to the temporary PDF
          } else if (pdfFile.contains('wound_care')) {
            title = "HOME_WOUND_CARE_TXT".tr();
            image = "assets/backgrounds/wound_care.jpg";
            tempPdfFile = await loadPdfFromAssets(
                'assets/resource/wound_care.pdf', 'wound_care_temp.pdf');
            pdfPath = tempPdfFile.path; // Path to the temporary PDF
          }

          searchResults.add({
            'title': title,
            'image': image,
            'pdfFile': pdfPath,
            'fileName': pdfFile,
            'isPdf': true
          });
        }
        List<Map<String, dynamic>> searchResultsCopy = searchResults.toList();
        if (searchPhrasesCardResult.isNotEmpty) {
          searchResults.add({
            'title': "RES_MAIN_PHRASES".tr(),
            'image': "assets/backgrounds/phrases.png",
            'isPdf': false,
            'item': searchPhrasesCardResult,
            'isPhrases': true,
          });
        }
        if (searchSentencesCardResult.isNotEmpty) {
          searchResults.add({
            'title': "RES_SENTENCE_TXT".tr(),
            'image': "assets/backgrounds/sentences.png",
            'isPdf': false,
            'item': searchSentencesCardResult,
            'isPhrases': false,
          });
        }
        handleSearchResults(searchResults);
        for (var result in searchResultsCopy) {
          String pdfPath = result['pdfFile'];
          String fileName = result['fileName'];
          result['pages'] = highlightData[fileName];
          if (result['pages'] != null) {
            result['pages'] = await HighlightService.highlightPdf(
              pdfPath, // Path to the original PDF
              result['pages'], // Highlight data for the current PDF file
              pdfPath, // Output path for the highlighted PDF
            );
            highlightedPdfs.add(pdfPath);
          } else {
            print("No highlights available for $fileName");
          }
        }
      } else {
        // ignore: use_build_context_synchronously
        ServerTimeoutDialog.showTimeoutDialog(context, 'pdf');
      }
    } catch (e) {
      print("Error during search: $e");
      SearchService.showResult(context, 'RES_SEARCH_ERROR'.tr());
    } finally {
      setState(() {
        isLoadingNotifier.value = false; // Stop the loading indicator
      });
    }
  }

  void handleSearchResults(List<Map<String, dynamic>> results) {
    setState(() {
      if (results.isEmpty) {
        _clearSearch();
        currentQuery = '';
        showSearchHistory = false;
        SearchService.showResult(context, 'RES_SEARCH_NOT_FOUND_BODY'.tr());
      } else {
        searchResults = results;
        isLoadingNotifier.value = false;
        showSearchHistory = false;
        pdfHighlightStatus.clear();
      }
    });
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

  //Clear searchBar Value
  void _clearSearch() {
    setState(() {
      searchController.clear();
      _onSearchChanged('');
      showResults = false;
      FocusScope.of(context).requestFocus(_focusNode);
      showSearchHistory = true;
      searchResults.clear();
      highlightedPdfs.clear();
      currentQuery = '';
      filteredHistory = [];
      debugPrint(
          "Clearing search, showSearchHistory: $showSearchHistory, searchController.text: ${searchController.text}");
    });
  }

  @override
  void dispose() {
    debounce?.cancel();
    super.dispose();
  }

  bool _navigated = false;
  @override
  Widget build(BuildContext context) {
    _currentLanguageSelection = context.locale.toString();
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double appbarHeight = contextHeight * 0.08;
    if (selectedPdfPath != null && !_navigated) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                PdfViewerPage(
              appCurrentPage: widget.currentPage,
              bottomAppBar: widget.bottomNavigationBar,
              path: selectedPdfPath!,
              totalPage: totalPage,
              pagesWithHighlight: pagesWithHighlight,
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            transitionDuration: const Duration(
                milliseconds: 300), // Subtle fade effect duration
          ),
        ).then((_) {
          setState(() {
            selectedPdfPath = null;
            _navigated = false;
          });
        });
      });
    }
    double _scaledFontSize(BuildContext context, double baseSize) {
      final textScaleFactor = MediaQuery.of(context).textScaleFactor;
      return baseSize / textScaleFactor;
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      bottomNavigationBar: widget.bottomNavigationBar,
      // floatingActionButton: widget.floatingActionButton,
      // floatingActionButtonLocation: widget.floatingActionButtonLocation,
      appBar: AppBar(
        toolbarHeight: appbarHeight,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.red,
        flexibleSpace: Container(
          margin: EdgeInsets.only(top: contextHeight * 0.02),
          child: Row(
            children: [
              // Back button
              Container(
                alignment: Alignment.centerLeft,
                margin: EdgeInsets.only(left: contextWidth * 0.03),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_sharp,
                    color: Colors.white,
                  ),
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
              // Search bar
              if (selectedPdfPath == null) ...[
                SizedBox(
                  width: contextWidth * 0.67,
                  child: Container(
                    // width: conte,
                    height: appbarHeight * 0.65,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: ValueListenableBuilder<bool>(
                        valueListenable: isLoadingNotifier,
                        builder: (context, isLoading, child) {
                          return AbsorbPointer(
                            absorbing:
                                isLoading, // Disable interactions if loading
                            child: Opacity(
                              opacity: isLoading
                                  ? 0.5
                                  : 1.0, // Reduce opacity if loading
                              child: TextField(
                                enabled: !isResultListDisabled,
                                controller: searchController,
                                focusNode: _focusNode,
                                decoration: InputDecoration(
                                  hintText: 'RES_SEARCH_SEARCH'.tr(),
                                  hintStyle: TextStyle(color: Colors.grey[600]),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                      vertical: 10.0),
                                  suffixIcon: searchController.text.isNotEmpty
                                      ? IconButton(
                                          icon: Icon(Icons.clear),
                                          onPressed: _clearSearch,
                                        )
                                      : null,
                                ),
                                style: TextStyle(
                                    color: Colors.black,
                                    fontSize: _scaledFontSize(context, 18)),
                                onChanged: (value) {
                                  _onSearchChanged(value);
                                  setState(() {
                                    showSearchHistory = value.isEmpty;
                                    if (value.isNotEmpty) {
                                      _filterHistory(value);
                                    } else {
                                      filteredHistory = [];
                                    }
                                    showResults = value == currentQuery &&
                                        value.isNotEmpty;
                                  });
                                },
                                onSubmitted: (value) => _search(value),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Microphone button
                ValueListenableBuilder<bool>(
                  valueListenable: isLoadingNotifier,
                  builder: (context, isLoading, child) {
                    return AbsorbPointer(
                      absorbing: isLoading, // Disable interactions if loading
                      child: Opacity(
                        opacity:
                            isLoading ? 0.5 : 1.0, // Reduce opacity if loading
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: Icon(Icons.mic,
                                color: isMicPressed
                                    ? Colors.red
                                    : Colors.grey[600]),
                            onPressed: _toggleMic,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),

      body: Column(
        children: [
          if (selectedPdfPath == null)
            Expanded(
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: TextButton.icon(
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                builder: (BuildContext context) {
                                  return FilterModal(
                                    currentFilters:
                                        selectedFilters, // Pass the current selected filters
                                    onFiltersChanged:
                                        (Set<String> updatedFilters) {
                                      setState(() {
                                        selectedFilters = updatedFilters;
                                      });
                                      if (searchController.text != "" &&
                                          updatedFilters.isEmpty) {
                                        _search(searchController.text);
                                        return;
                                      }
                                      if (searchController.text != "") {
                                        _search(searchController.text);
                                      }
                                    },
                                  );
                                },
                              );
                            },
                            icon: const Icon(Icons.filter_list),
                            label: Text('RES_SEARCH_FILTER_TITLE'.tr()),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.red,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: selectedPdfPath == null
                              ? showResults &&
                                      searchController.text == currentQuery
                                  ? SearchResults.buildResultList(
                                      context,
                                      searchResults,
                                      _checkPdfExist,
                                      widget.currentPage,
                                      AudioPlayerService(),
                                      isResultListDisabled)
                                  : showSearchHistory ||
                                          searchController.text.isNotEmpty
                                      ? SearchResults.buildSearchHistory(
                                          context,
                                          searchController.text.isNotEmpty
                                              ? filteredHistory
                                              : searchHistory, (query) {
                                          searchController.text = query;
                                          _search(query);
                                        }, (query) {
                                          _deleteSearchQuery(query);
                                        }, isResultListDisabled)
                                      : const Center(
                                          child: Text('No results to display'))
                              : isHighlighting
                                  ? const Center(
                                      child: SpinKitDoubleBounce(
                                      color: Colors.redAccent,
                                      size: 50.0,
                                    ))
                                  : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: isLoadingNotifier,
                    builder: (context, isLoading, child) {
                      return isLoading
                          ? const Center(
                              child: SpinKitDoubleBounce(
                              color: Colors.redAccent,
                              size: 50.0,
                            ))
                          : const SizedBox.shrink();
                    },
                  ),
                  if (isResultListDisabled)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black.withOpacity(0.5),
                        child: const Center(
                          child: CustomRecordingWaveWidget(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
