import 'dart:core';
import 'dart:io';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kasih_cross_lingual_app/features/resources/musicPlayerPage/server_timeout_dialog.dart';
import 'package:kasih_cross_lingual_app/features/resources/musicPlayerPage/youtube_video_player_page.dart';
import 'package:path_provider/path_provider.dart';
// import 'package:url_launcher/url_launcher.dart';
import 'package:record/record.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'search_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kasih_cross_lingual_app/core/api/server.dart';   // For server
import 'package:kasih_cross_lingual_app/core/api/api_gateway_service.dart';   // For API
import 'package:kasih_cross_lingual_app/app/appBar.dart';  // For Kasih App Bar

class MusicPlayerPage extends StatefulWidget {
  const MusicPlayerPage({super.key});
  // final IndexControl currentPage;

  @override
  State<MusicPlayerPage> createState() => _MusicPlayerPageState();
}

class _MusicPlayerPageState extends State<MusicPlayerPage> {
  List<String> searchHistory = []; // Maintain search history here
  String currentLanguage = 'RES_CHINESE';
  List<String> dropdownItem = [
    'RES_CHINESE',
    'RES_TAIWANESE',
    'RES_HAKKA',
    'RES_ENGLISH',
    'RES_INDONESIAN',
  ];
  List<String> languageIndex = ['zh', 'tai', 'hakka', 'en', 'id'];    // Newly added Hakka
  TextEditingController textEditingController = TextEditingController();
  FocusNode musicSearchFocusNode = FocusNode(); // Add a FocusNode for the search bar
  bool isRecord = false;
  bool isMicPressed = false;
  late AudioController audioController = AudioController();
  AudioEncoder encoder = AudioEncoder.wav;
  String base64String = "";
  List<dynamic> songDetails = [];
  List<Map<String, String>> recommendedSongs = [];
  final AudioRecorder record = AudioRecorder();
  int recordNumber = 0;
  int selectedLanguageIndex = 0;
  bool _notFound = false;
  bool _isLoading = false;
  bool micTriggeredSearch = false; // Flag for mic-triggered searches
  late ValueNotifier<bool> isLoadingNotifier = ValueNotifier(false);
  bool isResultListDisabled = false;
  FocusNode _focusNode = FocusNode();
  TextEditingController searchController = TextEditingController();
  List<dynamic> searchResults = [];
  bool showResults = false;
  bool showSearchHistory = false;
  //String _currentLanguageSelection = 'zh'; // Initialize with a default value
  bool hasSearched = false; // Indicates if a search has been conducted
  final api = ApiGatewayService();

  @override
  void initState() {
    super.initState();
    //audioController = AudioController(refresh);
    if (Platform.isIOS) {
      encoder = AudioEncoder.pcm16bits;
    } else {
      encoder = AudioEncoder.wav;
    }
    loadSearchHistory();
    getRecommendations(languageIndex[selectedLanguageIndex]);
    //_currentLanguageSelection = languageIndex[selectedLanguageIndex]; // Set the value
    WidgetsBinding.instance.addPostFrameCallback((_) {
      musicSearchFocusNode.unfocus();
    });
  }


  // Load search history from local storage
  Future<void> loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      // Use a unique key for the music page search history
      searchHistory = prefs.getStringList('musicSearchHistory') ?? [];
    });
  }

  // Save search history to local storage
  Future<void> saveSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    // Use the same unique key to save the search history
    await prefs.setStringList('musicSearchHistory', searchHistory);
  }

  void refresh() {
    setState(() {
      musicSearchFocusNode.unfocus();
    });
  }

  @override
  void dispose() {
    textEditingController.dispose();
    musicSearchFocusNode.dispose();
    _focusNode.dispose();
    record.dispose();
    super.dispose();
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
          //numChannels: 1,
          path: audioController.getCurrentAudioPath(),
          // encoder: encoder,
          // bitRate: 128000,
          // samplingRate: 16000,
        );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("RECORD_START_FAIL".tr(args: [e.toString()]))),
          );
          print("錄音啟動失敗: $e");
        }

        setState(() {     // redundant setState, can be removed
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

      print(languageIndex[selectedLanguageIndex]);

      final fileBytes =
      await File(audioController.getCurrentAudioPath()).readAsBytes();
      // audioController.setBase64String(base64Encode(fileBytes));
      isRecord = false;
      // audioController.setfromLanguage(languageIndex[selectedLanguageIndex]);
      // audioController.setToLanguage(languageIndex[selectedLanguageIndex]);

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
          textEditingController.text = value
              .toLowerCase()
              .replaceAll('.', '')
              .replaceAll('!', '')
              .replaceAll('?', ''); // Update search bar text
        });

        // Trigger the search without toggling the keyboard
        _performSearch(); // This will trigger the search logic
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

  Future<void> getRecommendations(String language) async {
    setState(() {
      _isLoading = true;
    });

    String languageCode = '';
    if (language == 'zh') {
      languageCode = 'MA';
    } else if (language == 'tai') {
      languageCode = 'TA';
    } else if (language == 'hakka') {   // Newly added for Hakka
      languageCode = 'HA';
    } else if (language == 'en') {
      languageCode = 'EN';
    } else if (language == 'id') {
      languageCode = 'IND';
    }

    final url = Uri.parse(MUSIC_RECOMMENDATION_SERVER);

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'language_code': languageCode,
        }),
      ).timeout(const Duration(seconds: 5), onTimeout: () {
        return http.Response("Request Time Out", 404);
      });

      setState(() {
        _isLoading = false;
      });

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is List && data.isNotEmpty) {
          print('Parsed Recommendations: $data'); // Debug the parsed data
          setState(() {
            // Safely parse the response data
            recommendedSongs = List<Map<String, String>>.from(
              data.map((item) => {
                'song_name': item['song_name']?.toString() ?? 'Unknown Song',
                'artist': item['artist']?.toString() ?? 'Unknown Artist',
                'url': item['url']?.toString() ?? '',
              }),
            ).take(3).toList(); // Limit to 3 songs
          });
        } else {
          setState(() {
            recommendedSongs = [];
          });
          print("No recommendations received.");
        }
      } else {
        print('Failed to fetch recommendations.');
        setState(() {
          recommendedSongs = [];
        });
      }
    } catch (e) {
      print('Error fetching recommendations: $e');
      ServerTimeoutDialog.showTimeoutDialog(context, 'music');
    }
  }

  Future getSongName(String songName, String language) async {
    setState(() {
      _isLoading = true;
    });
    String chinese = "RES_CHINESE".tr();
    String taiwanese = "RES_TAIWANESE".tr();
    String indonesian = "RES_INDONESIAN".tr();
    String english = "RES_ENGLISH".tr();
    String hakka = "RES_HAKKA".tr();
    if (language.tr() == chinese) {
      language = 'MA';
    } else if (language.tr() == taiwanese) {
      language = 'TA';
    } else if (language.tr() == english) {
      language = 'EN';
    } else if (language.tr() == indonesian) {
      language = 'IND';
    } else if (language.tr() == hakka) {
      language = 'HA';
    } else {
      language = '';
    }
    final url = Uri.parse(MUSIC_SEARCH_SERVER);
    await Future.delayed(const Duration(milliseconds: 100));
    try {
      final response = await http
          .post(url,
          headers: {"Content-Type": "application/json"},
          body: json.encode({
            'song_name': songName,
            'language_code': language,
          }))
          .timeout(const Duration(seconds: TIMEOUT_DURATION), onTimeout: () {
        return http.Response("Request Time Out", 404);
      });
      setState(() {
        _isLoading = false;
      });
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          songDetails = data;
          _notFound = data.isEmpty;
        });
        return data;
      }
    } catch (e) {
      ServerTimeoutDialog.showTimeoutDialog(context, 'music');
      return [];
    }
  }

  Future<void> _performSearch() async {
    final query = textEditingController.text.trim(); // Use searchController.text
    if (query.isEmpty){
      debugPrint('No query returned or empty search query.');
      setState(() {
        textEditingController.clear(); // Clear the text field
        musicSearchFocusNode.unfocus(); // Ensure the search bar is unfocused
      });
    }

    if (!searchHistory.contains(query)) {
      setState(() {
        searchHistory.insert(0, query); // Add new search term to history
        if (searchHistory.length > 10) {
          searchHistory.removeLast();
        }
      });
      await saveSearchHistory(); // Save updated history to local storage
    }

    await getSongName(query, currentLanguage);
    setState(() {
      hasSearched = true; // Mark as searched
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, subtitle: "RES_MUSIC_PLAYER".tr()),
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.01),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Logo Container
                    Container(
                      width: 120.0, // Adjusted width
                      height: 120.0, // Adjusted height
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.0),
                        color: Colors.white, // Matches app background color
                      ),
                      child: Image.asset(
                        'assets/backgrounds/Song_Logo.png',
                        fit: BoxFit.contain, // Ensure the logo fits well
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    // Dropdown
                    Expanded(
                      child: Container(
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
                              await getRecommendations(languageIndex[selectedLanguageIndex]);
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
                    ),
                  ],
                ),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.01),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20.0),
                          border: Border.all(
                            color: Colors.grey,
                            width: 2.0,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: TextField(
                            controller: textEditingController,
                            focusNode: musicSearchFocusNode,
                            decoration: InputDecoration(
                              hintText: 'SEARCH_TEXT'.tr(),
                              border: InputBorder.none,
                            ),
                            onSubmitted: (value) {
                              micTriggeredSearch = false;
                              _performSearch(); // Perform the search directly
                            },
                            onTap: () async {
                              // Unfocus the keyboard before navigating
                              musicSearchFocusNode.unfocus();

                              // Navigate to the search page
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SearchScreen(searchHistory: searchHistory, selectedLanguageIndex: selectedLanguageIndex),
                                ),
                              );

                              if (result != null) {
                                debugPrint('Received search query: $result'); // Log the returned query

                                setState(() {
                                  textEditingController.text = result; // Populate the search bar
                                  micTriggeredSearch = false; // Reset the mic-triggered flag
                                });

                                // Explicitly call _performSearch() after setting the text
                                _performSearch();
                              } else {
                                debugPrint('No query returned from SearchScreen.');
                                setState(() {
                                  textEditingController.clear(); // Clear the text field
                                  musicSearchFocusNode.unfocus(); // Ensure the search bar is unfocused
                                });
                              }
                            },

                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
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
                        ),
                        child: Icon(
                          Icons.mic_rounded,
                          color: isMicPressed ? Colors.red : Colors.white,
                          size: 20.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16.0),
              if (_isLoading)
                const SpinKitCircle(color: Colors.red, size: 50.0),
              if (hasSearched && !_isLoading && songDetails.isEmpty) ...[
                Center(
                  child: Text(
                    'RES_MUSIC_NOT_FOUND'.tr(), // Add a localized string for "No Results"
                    style: const TextStyle(fontSize: 20, color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              if (songDetails.isNotEmpty && !_isLoading) ...[
                Text(
                  "SEARCH_RESULTS".tr(),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8.0),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: songDetails.length,
                  itemBuilder: (context, index) {
                    final song = songDetails[index];
                    final thumbnailUrl = song['url'] != null && song['url']!.isNotEmpty
                        ? 'https://img.youtube.com/vi/${song['url']}/0.jpg'
                        : 'assets/backgrounds/Thumbnail_Default.png';

                    return ListTile(
                      leading: Container(
                        width: 80.0,
                        height: 150.0,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.0),
                          image: DecorationImage(
                            image: thumbnailUrl.startsWith('http')
                                ? NetworkImage(thumbnailUrl)
                                : AssetImage(thumbnailUrl) as ImageProvider,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      title: Text(
                        song['song_name'] ?? 'Unknown Song',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        "Artist: ${song['artist'] ?? 'Unknown Artist'}",
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      onTap: () {
                        final songUrl = song['url'];
                        if (songUrl != null && songUrl.isNotEmpty) {
                          // Pass only the video ID (YouTubePlayerController accepts it)
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VideoPlayerPage(videoId: songUrl),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Invalid video URL')),
                          );
                        }
                      },
                    );
                  },
                ),
              ],
              if (!_isLoading && recommendedSongs.isNotEmpty) ...[
                Text(
                  'RECOMMENDED_SONGS'.tr(),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16.0),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3, // Show 3 boxes horizontally
                      mainAxisSpacing: 10.0, // Spacing between rows
                      crossAxisSpacing: 10.0, // Spacing between columns
                      childAspectRatio: 1, // Make items square
                    ),
                    itemCount: recommendedSongs.length,
                    itemBuilder: (context, index) {
                      final song = recommendedSongs[index];
                      final thumbnailUrl = song['url'] != null && song['url']!.isNotEmpty
                          ? 'https://img.youtube.com/vi/${song['url']}/0.jpg'
                          : 'assets/backgrounds/Thumbnail_Default.png';
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  VideoPlayerPage(videoId: song['url'] ?? ''),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.0),
                                  image: DecorationImage(
                                    image: NetworkImage(thumbnailUrl),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              song['song_name'] ?? 'Unknown Song',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                            Text(
                              song['artist'] ?? 'Unknown Artist',
                              style: const TextStyle(fontSize: 10, color: Colors.grey),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ] else if (!_isLoading && recommendedSongs.isEmpty) ...[
                Text('NO_RECOMMENDATIONS'.tr(), style: const TextStyle(color: Colors.red)),
              ],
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