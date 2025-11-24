import 'dart:convert';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:http/http.dart' as http;
// import 'package:path/path.dart';   // 出現Error（與BuildContext Context有衝突）
import 'package:record/record.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
// import '../../translationPage/mi2sApis/socket_tts.dart';
// import '../../controls/control_audio_transHistory.dart';
//import 'package:kasih_cross_lingual_app/controls/control_page_and_auth.dart';
import 'package:easy_localization/easy_localization.dart';
// import 'package:kasih_cross_lingual_app/translationPage/mi2sApis/http_stt.dart';
// import 'package:kasih_cross_lingual_app/translationPage/mi2sApis/translate.dart';
import 'audioController.dart';
//import 'package:animated_custom_dropdown/custom_dropdown.dart';
//import 'package:showcaseview/showcaseview.dart';
//import 'package:kasih_cross_lingual_app/main.dart';   // For class TutorialState (use for showing Tutorial)
//import 'package:provider/provider.dart'; // For didChangeDependencies function
import 'package:kasih_cross_lingual_app/features/resources/chatbotPage/video_output.dart';  // For video player
import 'package:kasih_cross_lingual_app/features/resources/chatbotPage/answer_class.dart';  // For Answer class
import 'package:kasih_cross_lingual_app/features/resources/chatbotPage/video_dictionary.dart';  // For video dictionary
//import 'package:kasih_cross_lingual_app/core/api/server.dart';   // For server
import 'package:kasih_cross_lingual_app/core/api/api_gateway_service.dart';   // For API
import 'package:kasih_cross_lingual_app/app/appBar.dart';  // For Kasih App Bar

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({Key? key}) : super(key: key);
  // final IndexControl currentPage;

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {

  // Global keys for the widget for the tutorial
  final GlobalKey languageMenu = GlobalKey();
  final GlobalKey questionContainer = GlobalKey();
  final GlobalKey micButton = GlobalKey();
  final GlobalKey sendButton = GlobalKey();
  late TutorialState tutorialState;
  late BuildContext showcaseContext;

  //late final SingleSelectController<String> _dropDownMenuController;
  final TextEditingController _textEditingController = TextEditingController();
  String language = 'zh'; // 一切語言根據此頁面的語言選定

  // Define the languageListMap
  Map<String, String> languageListMap = {
    "id": 'RES_CHATBOT_LANG_INDO'.tr(),
    "zh": 'RES_CHATBOT_LANG_CHINESE'.tr(),
    "tai": 'RES_CHATBOT_LANG_TAIWANESE'.tr(),
    "en": 'RES_CHATBOT_LANG_ENGLISH'.tr(),
    "hakka":'RES_CHATBOT_LANG_HAKKA'.tr(),
  };
  bool isPressed = false;
  bool isMicPressed = false;
  String temp_wav = "";
  String speechRecognitionAudioPath = "";
  String base64String = "";
  Answer answer = Answer(type: "", data: "", videoUrl: "");
  String inputText = "";
  late AudioEncoder audioEncoder;
  AudioEncoder encoder = AudioEncoder.wav;
  bool isRecord = false;
  bool isNeedSendSpeechRecognition = false;
  final AudioRecorder record = AudioRecorder();
  final AudioController audioController = AudioController();
  final audioPlayer = AudioPlayer();
  final api = ApiGatewayService();
  late FocusNode searchFocusNode; // Add focus node for the search bar

  @override
  void initState() {
    super.initState();
    searchFocusNode = FocusNode(); // Initialize the focus node
    // audioController = AudioPlayRecordController(refresh);
    if (Platform.isIOS) { //IOS
      encoder = AudioEncoder.pcm16bits;   // are you sure you want raw PCM
    } else {  // Android
      encoder = AudioEncoder.wav;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Unfocus search bar when returning to SearchScreen
      searchFocusNode.unfocus();
    });
    //_dropDownMenuController = SingleSelectController<String>(languageListMap[language]!);
  }

  @override
  void dispose() {
    searchFocusNode.dispose(); // Dispose of the focus node
    _textEditingController.dispose();
    //_dropDownMenuController.dispose();
    audioPlayer.dispose();
    record.dispose();
    // tutorialState.removeListener(_tutorialListener);
    super.dispose();
  }

  void refresh() {
    setState(() {});
  }

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //   tutorialState = context.read<TutorialState>();
  //   tutorialState.addListener(_tutorialListener);
  // }

  // void startTutorial() {
  //   ShowCaseWidget.of(showcaseContext).startShowCase([
  //     languageMenu,
  //     questionContainer,
  //     micButton,
  //     sendButton,
  //   ]);
  // }

  // void _tutorialListener() {
  //   if (tutorialState.startTutorial == 2) {
  //     WidgetsBinding.instance.addPostFrameCallback((_) {  // 確保在UI建立後執行
  //       startTutorial();
  //     });
  //     tutorialState.resetTutorial();
  //   }
  // }
  
  Future<void> _dialogBuilder(BuildContext context, String message) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Text(message),
          actions: <Widget>[
            TextButton(
              style: TextButton.styleFrom(
                textStyle: Theme.of(context).textTheme.labelLarge,
              ),
              child: Text('RES_CHATBOT_CONFIRM'.tr()),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  double _scaledFontSize(BuildContext context, double baseSize) { // 抵消
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;
    return baseSize / textScaleFactor;
  }

  void _toggleMic(String currentLanguageCode) async {
    setState(() {
      isMicPressed = !isMicPressed;
    });

    print(currentLanguageCode);

    if (!isRecord) {
      setState(() {
        isRecord = true;
      });
      if (await record.hasPermission()) {
        Directory tempDir = await getTemporaryDirectory();
        print(tempDir.path);
        String path = "${tempDir.path}/record.wav";
        audioController.setCurrentAudioPath(path); // 儲存路徑

        try {
          await record.start(
          const RecordConfig(
            encoder: AudioEncoder.wav,
            sampleRate: 16000,
            numChannels: 1,
          ),
          //numChannels: 1,
          path: path,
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
      }
    } else {
      // Stop recording and process
      setState(() {
        isRecord = false;
      });

      await record.stop();
      String path = audioController.getCurrentAudioPath();
      if (path.isEmpty) {
        print("錄音路徑為空，無法讀取檔案");
        return;
      }

      try {
        final fileBytes = await File(path).readAsBytes();
        //String base64Audio = base64Encode(fileBytes);
        //String sttText = await speech2text(base64Audio, currentLanguageCode, context);
        String sttText = await api.speechToText(
          wavBytes: fileBytes,
          originLang: currentLanguageCode,
        );

        if (sttText.isEmpty || sttText == '<{silent}>') {
          _dialogBuilder(context, 'RES_CHATBOT_NO_SOUND'.tr());
          setState(() {
            _textEditingController.text = "";
            answer.data = "";   // Set answer data
          });
          return;
        }
        // 更新 UI 並取得回答
        String questionText = sttText.toLowerCase();
        setState(() {
          _textEditingController.text = questionText;
          // question = questionText; // 這行可以選擇性保留，如果需要在其他地方使用 question，例如用在其他API
        });

      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("STT_TIMEOUT".tr()))
        );
      }
    }
  }
  
  void textToSpeech(String currentLanguageCode) async{    // 有bug
    print(answer.answerData);
    final audioPath = await api.textToSpeech(
      text: answer.answerData, 
      language: currentLanguageCode
      );
    print("audioPath : $audioPath");
    audioPlayer.play(BytesSource(audioPath));
  }

  void ttsPressedFunction(String currentLanguageCode){
    if(answer.answerData.isNotEmpty) {
      String language = currentLanguageCode;
      print('Language is $language');
      textToSpeech(language);
    } else {
      _dialogBuilder(context, 'RES_CHATBOT_NO_ANSWER_TO_READ'.tr());
    }
  }

  String checkLanguageForGetAnswer() {  // 使用于連接回答問題的server (getAnswer server)
    if (this.language == 'hakka'){
      return 'HA';
    } else if (this.language == 'tai'){
      return 'TA';
    }
    return 'MA';
  }

  Future<String> translateLanguage(String inputText, String currentLanguageCode, String transLanguage) async {  // 呼叫翻譯API（英/印尼 轉中文）
    final response = await api.translate(
      text: inputText,
      originLang: currentLanguageCode,
      targetLang: transLanguage,
      );
    print(response);  
    return response;
  } 

  Future getAnswer(String question, String language) async {
    // database path 140.116.245.149:18080
    print(language);
    final url = Uri.parse('http://140.116.245.149:1111/get_answer');
    try {
      final response = await http.post(url,
          headers: {"Content-Type": "application/json"},
          body: json.encode({
            'question': question,
            'language': language,
          }));
      // print("response.statusCode is ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["answer"];
      } else {
        final error = jsonDecode(response.body);
        print('錯誤: ${error['error']}');
        return [];
      }
    } catch (e) {
      print('请求错误: $e');
      return [];
    }
  }

  void getAnswerPressedFunction(String currentLanguageCode) async {
    String inputText = _textEditingController.text.trim();
    print(currentLanguageCode);

    if (inputText.isNotEmpty) {
        String language = checkLanguageForGetAnswer();
        if (currentLanguageCode == 'en' || currentLanguageCode == 'id') {
          inputText = await translateLanguage(inputText, currentLanguageCode, 'zh');  // Translate to 'zh'
        }
        String value = await getAnswer(inputText, language);    // Get answer
        if (value.isNotEmpty) {
          if (currentLanguageCode == 'en' || currentLanguageCode == 'id'){
            value = await translateLanguage(value, 'zh', currentLanguageCode);    // Translate back to ENG or IND if current language code is those languages
          }
          // 檢查是不是在 videoDictList 裡
          final match = videoDictList.firstWhere(
            (item) => item['question'] == value,
            orElse: () => {}, // Return empty map if not found
          );
          if (match.isNotEmpty) {
            // 找到影片題目 → 播放影片並顯示文字解答
            setState(() {
              answer.type = "video";
              // 根據 currentLanguageCode 選擇正確的 text_answer
              if (currentLanguageCode == "tai") {
                answer.data = match['text_answer_TA'];
              } else if (currentLanguageCode == "hakka") {
                answer.data = match['text_answer_HA'];
              } else {
                // 預設 zh
                answer.data = match['text_answer'];
              } 
              answer.videoUrl = match['url'];
              print(match['url']);
            });
          } else {
            // 一般文字回答
            setState(() {
              answer.type = "text";
              answer.data = value;
              answer.videoUrl = "";
            });
          }
        }
      } else {
      _dialogBuilder(context, 'RES_CHATBOT_INSERT_FIRST'.tr());
    }
  }
  
  @override
  Widget build(BuildContext context) {
    //final String currentLanguageCode = context.locale.languageCode; // 獲取當前語言代碼，背景語言切換時，會自動build過，所以可以使用final
    return Builder(
      builder: (context){
        showcaseContext = context;
        return Scaffold(
          appBar: buildAppBar(context, subtitle: "RES_CHATBOT".tr()),
          resizeToAvoidBottomInset: false,
          body: GestureDetector(
            onTap: () {
              searchFocusNode.unfocus(); // Dismiss the keyboard when tapping outside
            },
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Container(
                    height: 50, // <-- 調這裡控制高度
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.red, width: 0.75),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true, // <-- 撐滿寬度，避免變窄
                        value: languageListMap[language] ?? languageListMap["zh"], // <-- 綁定目前的key
                        items: languageListMap.values.map((value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(
                              value,
                              style: TextStyle(
                                fontSize: _scaledFontSize(context, 14),
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis, // 文字過長時不會撐爆
                            ),
                          );
                        }).toList(),
                        onChanged: (String? selectedValue) {
                          if (selectedValue == null) return;
                          setState(() {
                            // value -> key
                            language = languageListMap.entries
                                .firstWhere((entry) => entry.value == selectedValue)
                                .key;
                            // debug
                            print("Current key is $language");
                            //print("current page is ${widget.currentPage.getCurrentPage()}");
                          });
                        },
                        dropdownColor: Colors.white,
                        iconSize: 22, // 可調整展開箭頭大小
                        // 可加上對齊讓文字靠左
                        alignment: Alignment.centerLeft,
                      ),
                    ),
                  ),
                ),

                Expanded  (
                  //flex: 6,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        // border: Border.all(color: Colors.yellow, width: 3.0),
                        borderRadius: BorderRadius.circular(15.0),
                        color: Colors.grey[300],
                      ),
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.topLeft,
                                  child: answer.answerType == "video"
                                    ? VideoOutput(url: answer.answerVideoUrl) // 影片播放
                                    : Text(   // 文字輸出
                                        answer.answerData.isNotEmpty ? answer.answerData : 'RES_CHATBOT_NO_QUESTION'.tr(),
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                ),
                                const SizedBox(height: 12.0),
                                Align(
                                  alignment: Alignment.topLeft,
                                  child: answer.answerType == "video"
                                    ? Text(   // 文字輸出
                                        // answer.answerData.isNotEmpty ? answer.answerData : 'RES_CHATBOT_NO_QUESTION'.tr(),
                                        answer.answerData,
                                        style: const TextStyle(fontSize: 16),
                                      )
                                    : const SizedBox.shrink(), // 什麼都不顯示 (縮小)(零大小的 widget)
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            bottom: 8.0,
                            right: 8.0,
                            child: IconButton(
                              icon: const Icon(Icons.volume_up),
                              onPressed: () =>ttsPressedFunction(language),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8.0),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15.0),
                      border: Border.all(
                        color: Colors.grey,
                        width: 2.0,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: TextField(
                        controller: _textEditingController,
                        focusNode: searchFocusNode,
                        decoration: InputDecoration(
                          hintText: 'RES_CHATBOT_INSERT'.tr(),
                          border: InputBorder.none,
                        ),
                        onChanged: (text) {
                          setState(() {
                            inputText = text;
                          });
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8.0),
                Padding(
                  padding: const EdgeInsets.only(right: 16.0, bottom: 16.0),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // 麥克風按鈕在正中間
                      AvatarGlow(
                        endRadius: 40.0,
                        glowColor: Colors.red,
                        animate: isMicPressed,
                        duration: const Duration(milliseconds: 1000),
                        repeat: true,
                        repeatPauseDuration: const Duration(milliseconds: 100),
                        showTwoGlows: true,
                        child: ElevatedButton(
                          onPressed: () => _toggleMic(language),    // 換成language了
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isMicPressed ? Colors.white : Colors.red,
                            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                            shape: const CircleBorder(),
                          ),
                          child: Icon(
                            Icons.mic_rounded,
                            color: isMicPressed ? Colors.red : Colors.white,
                            size: 50.0,
                          ),
                        ),
                      ),

                      // 發送按鈕在右側，也有 AvatarGlow 效果
                      Align(
                        alignment: Alignment.centerRight,
                        child: AvatarGlow(
                          endRadius: 35.0,
                          glowColor: Colors.blue,
                          animate: true, // 可根據輸入狀態控制
                          duration: const Duration(milliseconds: 1000),
                          repeat: true,
                          repeatPauseDuration: const Duration(milliseconds: 100),
                          showTwoGlows: true,
                          child: ElevatedButton(
                            onPressed: () => getAnswerPressedFunction(language),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              padding: const EdgeInsets.all(12.0),
                              shape: const CircleBorder(),
                            ),
                            child: const Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 45.0,
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
    );
  }
}