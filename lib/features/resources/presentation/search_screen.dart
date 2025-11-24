/*
  Search Screen for phrases
*/

import 'dart:io';
//import 'dart:convert';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:easy_localization/easy_localization.dart'; // Ensure localization package is imported
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:vibration/vibration.dart';
import 'package:kasih_cross_lingual_app/core/api/api_gateway_service.dart';   // For API
import 'package:kasih_cross_lingual_app/app/appBar.dart';  // For Kasih App Bar
import 'package:kasih_cross_lingual_app/features/resources/models/card_function.dart';
import 'package:kasih_cross_lingual_app/features/resources/presentation/phrases.dart';
import 'widgets/play_language_voice.dart';
import 'package:path/path.dart' as path;

class SearchScreen extends StatefulWidget {
  final List<String> searchHistory;
  final List<String> path;

  const SearchScreen({Key? key, required this.path, required this.searchHistory}) : super(key: key);

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String currentLanguage = 'RES_CHINESE';
  List<String> dropdownItem = [
    'RES_CHINESE',
    'RES_TAIWANESE',
    'RES_HAKKA',
    'RES_ENGLISH',
    'RES_INDONESIAN',
  ];
  List<String> languageIndex = ['zh', 'tai', 'hakka', 'en', 'id'];
  TextEditingController textEditingController = TextEditingController();
  late FocusNode searchFocusNode; // Add focus node for the search bar
  bool isRecord = false;
  bool isMicPressed = false;
  late AudioController audioController = AudioController();
  AudioEncoder encoder = AudioEncoder.wav;
  final AudioRecorder record = AudioRecorder();
  int recordNumber = 0;
  int selectedLanguageIndex = 0;
  TextEditingController searchController = TextEditingController();
  bool isResultListDisabled = false;
  bool showResults = false;
  bool showSearchHistory = false;
  late ValueNotifier<bool> isLoadingNotifier = ValueNotifier(false);
  List<Map<String, String>> searchResults = [];
  final api = ApiGatewayService();

  @override
  void initState() {
    super.initState();
    //audioController = AudioPlayRecordController(refresh);
    searchFocusNode = FocusNode(); // Initialize the focus node
    if (Platform.isIOS) {
      encoder = AudioEncoder.pcm16bits;
    } else {
      encoder = AudioEncoder.wav;
    }
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   // Unfocus search bar when returning to SearchScreen
    //   searchFocusNode.unfocus();
    // });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await buildPhrasesCard(widget.path[0]); 
    });
  }

  void refresh() {
    setState(() {});
  }

  Future<void> processCardPathsForList(List<Map<String, String>> cards) async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final appDocPath = appDocDir.path;

    for (var card in cards) {
      if (card['urlImage'] != null) {
        card['urlImage'] = path.join(appDocPath, card['urlImage']!);
      }
      if (card['zh_voice'] != null) {
        card['zh_voice'] = path.join(appDocPath, card['zh_voice']!);
      }
      if (card['id_voice'] != null) {
        card['id_voice'] = path.join(appDocPath, card['id_voice']!);
      }
      if (card['en_voice'] != null) {
        card['en_voice'] = path.join(appDocPath, card['en_voice']!);
      }
      if (card['tai_voice'] != null) {
        card['tai_voice'] = path.join(appDocPath, card['tai_voice']!);
      }
      if (card['hakka_voice'] != null) {
        card['hakka_voice'] = path.join(appDocPath, card['hakka_voice']!);
      }
    }
  }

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
        print(tempDir.path);
        audioController.setCurrentAudioPath('${tempDir.path}/record$recordNumber.wav');
        recordNumber++;
        debugPrint('Audio path: ${audioController.getCurrentAudioPath()}');

        try {
          await record.start(
          const RecordConfig(
            encoder: AudioEncoder.wav,
            sampleRate: 16000,
            numChannels: 1,
          ),
          path: audioController.getCurrentAudioPath(),
        );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("RECORD_START_FAIL".tr(args: [e.toString()]))),
          );
          print("錄音啟動失敗: $e");
        }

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

      final fileBytes = await File(audioController.getCurrentAudioPath()).readAsBytes();
      // audioController.setBase64String(base64Encode(fileBytes));
      isRecord = false;
      // audioController.setfromLanguage(languageIndex[selectedLanguageIndex]);
      // audioController.setToLanguage(languageIndex[selectedLanguageIndex]);

      print(languageIndex[selectedLanguageIndex]);
      // Call speech2text and handle its output
      String value = await api.speechToText(
        wavBytes: fileBytes,
        originLang: languageIndex[selectedLanguageIndex],
      );

      debugPrint('Speech2Text Result: $value');

      setState(() {
        isResultListDisabled = false;
        isLoadingNotifier.value = false;
      });

      // Ensure the text is added to the search bar and trigger the search
      if (value.isNotEmpty && value != '<{silent}>') {
        setState(() {
          searchController.text = value
              .toLowerCase()
              .replaceAll('.', '')
              .replaceAll('!', '')
              .replaceAll('?', ''); // Update search bar text
          searchResults = [];
        });

        // Trigger the search without toggling the keyboard
        showResults = true; // Ensure results are shown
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

  void _onDonePressed() {
    // Unfocus the search bar to remove the blinking cursor
    searchFocusNode.unfocus();

    // Add a small delay to ensure the focus change is registered before returning the result
    Future.delayed(const Duration(milliseconds: 100), () {
      String searchQuery = searchController.text.trim(); // Get the query from the search bar
      debugPrint('Search query to return: $searchQuery'); // Debugging

      if (searchQuery.isNotEmpty) {
        _search(searchQuery);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('RES_LIVE_LEARNING_AREA_NO_QUERY_INSERT'.tr())));
      }
    });
  }

  void _search (String searchQuery) async {
    List<Map<String, String>> results = await findPhrasesCard(widget.path[0], searchQuery);
    // ✅ 把路徑補成絕對路徑，這樣下面 ListTile 的 leading 就能 Image.file 了
    await processCardPathsForList(results);
    if (results.isNotEmpty) {
      setState(() {
        searchResults = results;
        showResults = true;
        showSearchHistory = false;
      });
    } else {
      setState(() {
        print("No results found for query: $searchQuery");
        searchResults = [];
        showResults = false;
        showSearchHistory = true;
      });
    }
  }

  @override
  void dispose() {
    searchFocusNode.dispose(); // Dispose of the focus node
    record.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audioPlayerService = AudioPlayerService();
    // Limit search history to 10 entries
    List<String> limitedSearchHistory = widget.searchHistory.take(10).toList();
    print("Search History: ${widget.searchHistory}");

    return Scaffold(
      appBar: buildAppBar(context),
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        onTap: () {
          searchFocusNode.unfocus(); // Dismiss the keyboard when tapping outside
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6.0),
                decoration: BoxDecoration(
                  color: Colors.white, // Matches the background color
                  border: Border.all(color: Colors.grey, width: 1.5), // Adds a border around the dropdown
                  borderRadius: BorderRadius.circular(8.0), // Rounded corners
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: currentLanguage,
                    isExpanded: true, // Ensures the dropdown stretches within its container
                    onChanged: (String? newValue) async {
                      setState(() {
                        currentLanguage = newValue!;
                        selectedLanguageIndex = dropdownItem.indexWhere((item) => item == newValue);
                      });
                    },
                    items: dropdownItem.map((String item) {
                      return DropdownMenuItem<String>(
                        value: item,
                        child: Text(
                          item.tr(),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14), // Adjust font size for better alignment
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  // Search Bar
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(30.0),
                        border: Border.all(color: Colors.grey, width: 1.5),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: TextField(
                        controller: searchController,
                        focusNode: searchFocusNode, // Attach the focus node here
                        decoration: InputDecoration(
                          hintText: 'SEARCH_TEXT'.tr(), // Localized placeholder
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _onDonePressed(), // Handle "Enter" key press
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  // Mic Button
                  AvatarGlow(
                    endRadius: 30.0,
                    glowColor: Colors.red,
                    animate: isMicPressed,
                    duration: const Duration(milliseconds: 1000),
                    repeat: true,
                    showTwoGlows: true,
                    child: ElevatedButton(
                      onPressed: _toggleMic,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isMicPressed ? Colors.white : Colors.red,
                        padding: const EdgeInsets.all(10.0),
                        shape: const CircleBorder(),
                      ),
                      child: Icon(
                        Icons.mic_rounded,
                        color: isMicPressed ? Colors.red : Colors.white,
                        size: 24.0,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Display search history
              if (limitedSearchHistory.isNotEmpty) ...[
                Text(
                  'SEARCH_HISTORY'.tr(), // Localized header
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8.0),
              ],
              // else ...[
              //   Text(
              //     'NO_SEARCH_HISTORY'.tr(), // New fallback string for empty history
              //     style: const TextStyle(fontSize: 16, color: Colors.grey),
              //   ),
              // ],
              const SizedBox(height: 8.0),
              Expanded(
                child: showResults
                    // ✅ 有搜尋結果 → 顯示結果卡片
                    ? ListView.builder(
                        itemCount: searchResults.length,
                        itemBuilder: (context, index) {
                          final item = searchResults[index];

                          // 根據目前 dropdown 選的語言顯示對應文字
                          final langKey = languageIndex[selectedLanguageIndex];
                          final textToShow = item[langKey]!;
                          print('textToShow: $textToShow');

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              // ✅ 左邊圖片空間（目前用灰底框 + icon 代替）
                              leading: (item['urlImage'] != null && item['urlImage']!.isNotEmpty)
                              ? Image.file(
                                  File(item['urlImage']!),
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.image_outlined, color: Colors.white70),
                                ),
                              // ✅ 顯示當前語言的文字
                              title: Text(
                                textToShow,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              // // ✅ 類別（如果有）
                              // subtitle: item['category'] != null
                              //     ? Text(
                              //         item['category']!,
                              //         style: const TextStyle(
                              //           color: Colors.grey,
                              //           fontSize: 14,
                              //         ),
                              //       )
                              //     : null,

                              // ✅ 右邊的「>」按鈕
                              trailing: const Icon(Icons.chevron_right),

                              // ✅ 點擊跳到詳細頁
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => Phrases(
                                      type: widget.path[0],                // 你這邊就是 phrases / sentences
                                      category: item['category'] ?? '',    // 搜到的那張的分類
                                      audioPlayerService: audioPlayerService, // 這個你自己有的話傳
                                      search: true,
                                      name: [item['zh'] ?? item['en'] ?? item['id'] ??''], // 用這張卡的主文字當成要找的目標
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      )
                    // ✅ 沒搜尋結果 → 顯示搜尋歷史
                    : ListView.builder(
                        itemCount: limitedSearchHistory.length,
                        itemBuilder: (context, index) {
                          final item = limitedSearchHistory[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: GestureDetector(
                              onTap: () {
                                searchController.text = item;
                                _search(item);
                              },
                              child: Text(
                                item,
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              )

            ],
          ),
        ),
      ),
    );
  }
}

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