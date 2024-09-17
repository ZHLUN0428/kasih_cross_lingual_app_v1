import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/filter_modal.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/search_result.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/loading_indicator.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/services/pdf_services.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/services/search_services.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/services/highlight_services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import '../../controls/control_page_and_auth.dart';
import 'package:kasih_cross_lingual_app/controls/control_audio_transHistory.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:archive/archive.dart';
/*
To add more PDF to search Function simply add the path in ./services/pdf_servies
*/

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key, required this.currentPage}) : super(key: key);

  final IndexControl currentPage;
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ValueNotifier<bool> isLoadingNotifier = ValueNotifier<bool>(false);
  Set<String> selectedFilters = {
    'HOME_DAILY_CARE_TXT'.tr(),
    'HOME_DEMENTIA_CARE_TXT'.tr(),
    'HOME_WOUND_CARE_TXT'.tr()
  };
  Set<String> currentFilters = {
    'HOME_DAILY_CARE_TXT'.tr(),
    'HOME_DEMENTIA_CARE_TXT'.tr(),
    'HOME_WOUND_CARE_TXT'.tr()
  };
  bool isMicPressed = false;
  String? selectedPdfPath; //Pdf path for viewing pdf
  int? selectedPageIndex;
  int? currentPage = 0;
  int? totalPage;
  List<Map<String, dynamic>> searchResults = [];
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
  AudioEncoder encoder = AudioEncoder.wav;
  bool isRecord = false; //當前是否正在錄音
  late AudioPlayRecordController audioController; //Audio Saver
  final TranslationRecordControl translationControl =
      TranslationRecordControl(); //STT
  late var _currentLanguageSelection; //Current language

  @override
  void initState() {
    super.initState();
    _loadSearchHistory();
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

  //Load history from local mobile data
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
    if (searchController.text.isNotEmpty) {
      _filterHistory(searchController.text);
    }
    setState(() {});
  }

  void _highlightAndOpenPdf(String pdfPath, int pageIndex) async {
    setState(() {
      isHighlighting = true;
      selectedPdfPath = pdfPath;
      selectedPageIndex = pageIndex;
    });

    if (!highlightedPdfs.contains(pdfPath)) {
      await HighlightService.highlightPdfAsync(pdfPath, currentQuery, pageIndex,
          highlightedPdfs, pdfHighlightStatus);
      highlightedPdfs.add(pdfPath);
    }

    setState(() {
      isHighlighting = false;
    });
  }

  //Handle STT and state update when recording
  void _toggleMic() async {
    setState(() {
      isMicPressed = !isMicPressed;
    });
    if (!isRecord) {
      // Start recording
      setState(() {
        isRecord = true;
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
      isLoadingNotifier.value = true;
      searchResults = [];
      await record.stop();
      var fileBytes =
          await File(audioController.getCurrentAudioPath()).readAsBytes();
      audioController.setBase64String(base64Encode(fileBytes));
      isRecord = false;
      audioController.setfromLanguage(_currentLanguageSelection);
      audioController.setToLanguage(_currentLanguageSelection);

      List<String> value = await audioController
          .recognitionCurrentString(translationControl, noTts: true);
      if (value[0].isNotEmpty) {
        setState(() {
          searchController.text = value[0].toLowerCase();
        });
        // Automatically focus the search bar and open the keyboard
        FocusScope.of(context).requestFocus(_focusNode);
        _search(value[0].toLowerCase());
        showResults = true;
        // Check if search results are empty and show an alert
      } else {
        _showEmptyResultAlert();
      }

      isLoadingNotifier.value = false; // Set loading state to false when done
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
            style: TextStyle(color: Colors.red), // Reddish title text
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

  // void _search(String query) {
  //   if (query == "") {
  //     SearchService.showResult(context, 'RES_SEARCH_NO_TEXT'.tr());
  //     return;
  //   }
  //   if (query == currentQuery && currentFilters == selectedFilters) {
  //     return;
  //   }
  //   if (selectedFilters.isEmpty) {
  //     SearchService.showResult(context, 'RES_SEARCH_NO_FILTER'.tr());
  //     return;
  //   }
  //   currentFilters = selectedFilters;
  //   setState(() {
  //     isLoadingNotifier.value = true;
  //     showResults = true;
  //     searchResults.clear();
  //     highlightedPdfs.clear();
  //     currentQuery = query;
  //   });

  //   FocusScope.of(context).unfocus();

  //   SearchService.searchInPdfs(context, query, _saveSearchQuery, (results) {
  //     setState(() {
  //       if (results.isEmpty) {
  //         _clearSearch();
  //         currentQuery = '';
  //         showSearchHistory = true;
  //       } else {
  //         searchResults = results;
  //         isLoadingNotifier.value = false;
  //         showSearchHistory = false;
  //         pdfHighlightStatus.clear();
  //         for (var result in results) {
  //           pdfHighlightStatus[result['path']!] = false;
  //         }
  //         for (var result in results) {
  //           HighlightService.highlightPdfAsync(
  //               result['path']!,
  //               query,
  //               int.tryParse(result['pageIndex'] ?? '0')!,
  //               highlightedPdfs,
  //               pdfHighlightStatus);
  //         }
  //       }
  //     });
  //   }, (loading) {
  //     setState(() {
  //       isLoadingNotifier.value = loading;
  //     });
  //   }, currentFilters);
  // }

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
    print("query : " + query);
    if (query == "") {
      print("query : " + query);
      SearchService.showResult(context, 'RES_SEARCH_NO_TEXT'.tr());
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
    });

    FocusScope.of(context).unfocus(); // Unfocus the keyboard

    try {
      // Ensure the PDF files are loaded from assets
      await PDFService.loadPdfs();

      const String backendUrl =
          'http://140.116.245.149:8862/get_highlight_info';

      // Sending POST request to backend
      final response = await http.post(
        Uri.parse(backendUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({'keyword': query}),
      );

      if (response.statusCode == 200) {
        currentQuery = query;
        final highlightData =
            json.decode(response.body) as Map<String, dynamic>;
        List<Map<String, dynamic>> searchResults = [];

        // Get the temporary directory for storing the output PDFs
        final tempDir = await getTemporaryDirectory();
        // Iterate through the highlight data and process each file
        for (var entry in highlightData.entries) {
          String pdfFile = entry.key;
          var highlights = entry.value;

          String title = '';
          String image = '';
          String pdfPath = '';

          // Load the PDF from assets and write to temporary directory
          File tempPdfFile;

          print(pdfFile);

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
          print(title + image + pdfPath + pdfFile);

          searchResults.add({
            'title': title,
            'image': image,
            'pdfFile': pdfPath,
            'fileName': pdfFile, // Add the base file name for lookup
          });

          print(searchResults);
        }
        handleSearchResults(searchResults);
        for (var result in searchResults) {
          String pdfPath = result['pdfFile'];
          String fileName =
              result['fileName']; // This is just 'daily_care.pdf' etc.
          var highlights =
              highlightData[fileName]; // Use the base file name for lookup
          print('Processing file: $fileName, PDF Path: $pdfPath');

          if (highlights != null) {
            final outputPdfPath =
                '${tempDir.path}/${fileName}_output.pdf'; // Use the base file name for saving
            await HighlightService.highlightPdf2(
                pdfPath, // Path to the original PDF
                highlights, // Highlight data for the current PDF file
                outputPdfPath, // Output path for the highlighted PDF
                'Highlight Text' // Replace this with the actual text you want to highlight
                );
            print(searchResults);
            print('Highlighted PDF saved at: $outputPdfPath');
          } else {
            print("No highlights available for $fileName");
          }
        }
      } else {
        SearchService.showResult(context, 'RES_SEARCH'.tr());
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
        print("result : ");
        print(results);
        _clearSearch(); // Clear the search when there are no results
        currentQuery = ''; // Reset the current query
        showSearchHistory = true; // Show the search history
        SearchService.showResult(context, 'RES_SEARCH_NOT_FOUND_BODY'.tr());
      } else {
        searchResults = results; // Set the search results
        isLoadingNotifier.value = false; // Stop the loading indicator
        showSearchHistory = false; // Hide the search history

        pdfHighlightStatus.clear(); // Clear the previous highlight statuses
      }
    });
  }

  Future<void> _highlightPdfAsync(
      String pdfPath, String searchText, int pageIndex) async {
    /*
      Args: 
        1.PdfPath=pdf Relative Path
        2.searchText = Text to be searched
        3.pageIndex = Starting page to perform highlighting
    */
    await compute(HighlightService.highlightPdf,
        [pdfPath, searchText.toLowerCase(), pageIndex.toString()]);
    highlightedPdfs.add(pdfPath);
    pdfHighlightStatus[pdfPath] = true;
    setState(() {});
  }

  //Show History based on Current Input Query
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

  @override
  Widget build(BuildContext context) {
    _currentLanguageSelection =
        context.locale.toString(); // Fetch current language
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
                              controller: searchController,
                              focusNode: _focusNode,
                              decoration: InputDecoration(
                                hintText: 'RES_SEARCH_SEARCH'.tr(),
                                hintStyle: TextStyle(color: Colors.grey[600]),
                                border: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.symmetric(vertical: 10.0),
                                suffixIcon: searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: Icon(Icons.clear),
                                        onPressed: _clearSearch,
                                      )
                                    : null,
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
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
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
                              color:
                                  isMicPressed ? Colors.red : Colors.grey[600]),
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
            // Modify the Filter Search button to be wider and open the bottom modal
            if (selectedPdfPath == null)
              SizedBox(
                width:
                    double.infinity, // Make the button as wide as the container
                child: TextButton.icon(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (BuildContext context) {
                        return FilterModal(
                          currentFilters:
                              selectedFilters, // Pass the current selected filters
                          onFiltersChanged: (Set<String> updatedFilters) {
                            setState(() {
                              selectedFilters =
                                  updatedFilters; // Update the selected filters in parent state
                            });
                            if (searchController.text != "" &&
                                updatedFilters.isEmpty) {
                              _search(searchController.text);
                              return; // Trigger the search with the updated filters
                            }
                            if (searchController.text != "") {
                              _search(searchController
                                  .text); // Trigger the search with the updated filters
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
              child: Stack(
                children: [
                  selectedPdfPath == null
                      ? showResults && searchController.text == currentQuery
                          ? SearchResults.buildResultList(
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
}
