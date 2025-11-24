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

class SearchScreen extends StatefulWidget {
  final List<String> searchHistory;
  final int selectedLanguageIndex;

  const SearchScreen({Key? key, required this.searchHistory, required this.selectedLanguageIndex}) : super(key: key);

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<String> languageIndex = ['zh', 'tai', 'hakka', 'en', 'id'];
  TextEditingController textEditingController = TextEditingController();
  late FocusNode searchFocusNode; // Add focus node for the search bar
  bool isRecord = false;
  bool isMicPressed = false;
  late AudioController audioController = AudioController();
  AudioEncoder encoder = AudioEncoder.wav;
  final AudioRecorder record = AudioRecorder();
  int recordNumber = 0;
  //int selectedLanguageIndex = 0;
  TextEditingController searchController = TextEditingController();
  bool isResultListDisabled = false;
  bool showResults = false;
  bool showSearchHistory = false;
  late ValueNotifier<bool> isLoadingNotifier = ValueNotifier(false);
  List<dynamic> searchResults = [];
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Unfocus search bar when returning to SearchScreen
      searchFocusNode.unfocus();
    });
  }

  void refresh() {
    setState(() {});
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

      // Call speech2text and handle its output
      print(languageIndex[widget.selectedLanguageIndex]);
      String value = await api.speechToText(
        wavBytes: fileBytes,
        originLang: languageIndex[widget.selectedLanguageIndex],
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
        Navigator.pop(context, searchQuery); // Pass the query back to the previous page
      } else {
        Navigator.pop(context, null); // Return null if no query is entered
      }
    });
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
    // Limit search history to 10 entries
    List<String> limitedSearchHistory = widget.searchHistory.take(10).toList();
    print("Search History: ${widget.searchHistory}");

    return Scaffold(
      appBar: buildAppBar(context, subtitle: "RES_MUSIC_PLAYER".tr()),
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
              ] else ...[
                Text(
                  'NO_SEARCH_HISTORY'.tr(), // New fallback string for empty history
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
              const SizedBox(height: 8.0),
              Expanded(
                child: ListView.builder(
                  itemCount: limitedSearchHistory.length,
                  itemBuilder: (context, index) {
                    final item = limitedSearchHistory[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: GestureDetector(
                        onTap: () {
                          searchController.text =
                              item; // Populate the search bar with the selected history item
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
              ),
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