import 'dart:core';
import 'dart:io';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kasih_cross_lingual_app/controls/control_audio_transHistory.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:record/record.dart';
import 'package:kasih_cross_lingual_app/controls/control_page_and_auth.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class MusicPlayer extends StatefulWidget {
  const MusicPlayer({super.key});

  @override
  State<MusicPlayer> createState() => _MusicPlayerPageState();
}

class _MusicPlayerPageState extends State<MusicPlayer> {
  String currentLanguage = 'RES_CHINESE';
  // List<String> dropdownItem = ['國語', '台語', '客語', '印尼語'];
  List<String> dropdownItem = [
    'RES_CHINESE',
    'RES_TAIWANESE',
    'RES_ENGLISH',
    'RES_INDONESIAN',
  ];
  List<String> languageIndex = ['zh', 'tai', 'en', 'id'];
  List<Map<String, String>> youtubeLinks = [];
  String inputSongName = "";
  TextEditingController textEditingController = TextEditingController();
  bool isRecord = false;
  bool isMicPressed = false;
  late AudioPlayRecordController audioController;
  AudioEncoder encoder = AudioEncoder.wav;
  String base64String = "";
  List<dynamic> songDetails = [];
  final record = Record();
  int recordNumber = 0;
  int selectedLanguageIndex = 0;
  bool _notFound = false;
  bool _isLoading = false;
  final TranslationRecordControl translationControl =
      TranslationRecordControl();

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

      await record.stop();
      var fileBytes =
          await File(audioController.getCurrentAudioPath()).readAsBytes();
      audioController.setBase64String(base64Encode(fileBytes));
      isRecord = false;

      audioController.setfromLanguage(languageIndex[selectedLanguageIndex]);
      audioController.setToLanguage(languageIndex[selectedLanguageIndex]);

      List<String> value = await audioController
          .recognitionCurrentString(translationControl, context, noTts: true);
      if (value[0].isNotEmpty && value[0] != '<{silent}>') {
        setState(() {
          textEditingController.text = value[0].toLowerCase();
          inputSongName = textEditingController.text;
        });
        songDetails = await getSongName(inputSongName, currentLanguage);
        setState(() {});
      } else {
        return;
      }
    }
  }

  @override
  void initState() {
    super.initState();
    audioController = AudioPlayRecordController(refresh);
    if (Platform.isIOS) {
      encoder = AudioEncoder.pcm16bit;
    } else {
      encoder = AudioEncoder.wav;
    }
  }

  void refresh() {
    setState(() {});
  }

  String getHintText(String languageCode) {
    switch (languageCode) {
      case 'zh':
        return "請輸入歌名";
      case 'en':
        return "Please enter the song title";
      case 'id':
        return "Silakan masukkan judul lagu";
      default:
        return "Enter song title"; // 默认情况
    }
  }

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    // final double contextWidth = MediaQuery.of(context).size.width;

    List<Widget> getRecommendSongName(String language) {
      List<Widget> rowChildren = [];

      switch (language) {
        case "RES_TAIWANESE":
          rowChildren.add(
            GestureDetector(
              onTap: () async {
                setState(() {
                  textEditingController.text = "等你重回";
                  inputSongName = textEditingController.text;
                });
                songDetails = await getSongName(inputSongName, language);
                setState(() {});
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.blueGrey.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  "等你重回",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          );
          rowChildren
              .add(SizedBox(width: MediaQuery.of(context).size.width * 0.01));
          rowChildren.add(
            GestureDetector(
              onTap: () async {
                setState(() {
                  textEditingController.text = "雨之勃露斯";
                  inputSongName = textEditingController.text;
                });
                songDetails = await getSongName(inputSongName, language);
                setState(() {});
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.blueGrey.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  "雨之勃露斯",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          );
          break;

        case "RES_INDONESIAN":
          rowChildren.add(
            GestureDetector(
              onTap: () async {
                setState(() {
                  textEditingController.text = "Salam Alaikum";
                  inputSongName = textEditingController.text;
                });
                songDetails = await getSongName(inputSongName, language);
                setState(() {});
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.blueGrey.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  "Salam Alaikum",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          );
          break;

        // 你可以根据需要继续添加其他语言的case

        default:
          // 如果没有匹配的语言，添加一个默认的小部件或留空
          rowChildren.add(Container());
          break;
      }

      return rowChildren;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        toolbarHeight: MediaQuery.of(context).size.height * 0.08,
        flexibleSpace: Container(
          margin: EdgeInsets.only(top: contextHeight * 0.02),
          child: Container(
            alignment: Alignment.center,
            child: const Image(
              image: AssetImage("assets/backgrounds/Home_KasihLogo.png"),
            ),
          ),
        ),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.01,
              ),
              // logo image
              Container(
                height: 210,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/backgrounds/Song_Logo_2.png'),
                  ),
                ),
                child: const Center(
                  child: CircleAvatar(
                    radius: 79,
                    foregroundImage:
                        AssetImage('assets/backgrounds/Song_Logo_1.png'),
                  ),
                ),
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.01,
              ),
              DropdownButton<String>(
                value: currentLanguage,
                onChanged: (String? newValue) {
                  setState(() {
                    currentLanguage = newValue!;
                    selectedLanguageIndex =
                        dropdownItem.indexWhere((item) => item == newValue);
                  });
                },
                items: dropdownItem.map((String item) {
                  return DropdownMenuItem<String>(
                    value: item,
                    child: Text(item.tr()),
                  );
                }).toList(),
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.01,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: 10.0),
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
                          decoration: InputDecoration(
                            hintText: getHintText(IndexControl.languageTag),
                            border: InputBorder.none,
                          ),
                          onSubmitted: (value) async {
                            FocusManager.instance.primaryFocus?.unfocus();
                            inputSongName = value;
                            songDetails = await getSongName(
                                inputSongName, currentLanguage);
                            setState(() {});
                          },
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: MediaQuery.of(context).size.width * 0.01),
                  AvatarGlow(
                    endRadius:
                        40.0, // The glow radius, adjust this to control the glow size
                    glowColor: Colors.red, // Set the glow color
                    animate:
                        isMicPressed, // Enable glow only when the mic is pressed
                    duration:
                        const Duration(milliseconds: 1000), // Animation speed
                    repeat: true, // Keep repeating the glow
                    repeatPauseDuration: const Duration(
                        milliseconds: 100), // Pause between glow cycles
                    showTwoGlows: true, // Two-layered glow effect
                    child: ElevatedButton(
                      onPressed: _toggleMic,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isMicPressed
                            ? Colors.white
                            : Colors.red, // Dynamically set background color
                        padding: EdgeInsets.symmetric(
                            horizontal: 14.0,
                            vertical:
                                10.0), // Ensure original button size and padding
                      ),
                      child: Icon(
                        Icons.mic_rounded,
                        color: isMicPressed ? Colors.red : Colors.white,
                        size: 30.0, // Maintaining the same icon size as before
                      ),
                    ),
                  ),
                  const SizedBox(width: 10.0),
                ],
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 2, horizontal: 20.0),
                child: Row(
                  children: getRecommendSongName(currentLanguage),
                ),
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.02,
              ),
              Container(
                alignment: Alignment.center,
                child: _isLoading
                    ? const SpinKitSpinningLines(
                        color: Colors.red,
                        size: 90.0,
                      )
                    : _notFound
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.music_off,
                                color: Colors.red,
                                size: 48.0,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'RES_MUSIC_NOT_FOUND'.tr(),
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 24.0,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          )
                        : Container(
                            margin: EdgeInsets.only(
                                left: MediaQuery.of(context).size.width * 0.03,
                                right:
                                    MediaQuery.of(context).size.width * 0.03),
                            height: MediaQuery.of(context).size.height * 0.45,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            child: ListView.separated(
                              separatorBuilder: (context, index) => SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.01,
                              ),
                              itemCount: songDetails.length,
                              itemBuilder: (context, index) {
                                print("index : $index");
                                print(
                                    "songDetails.length : ${songDetails.length}");
                                if (index >= songDetails.length) {
                                  return Container();
                                }
                                final song = songDetails[index];
                                final songUrl = song['url'];
                                return Card(
                                  color: Colors.blueGrey.withOpacity(0.9),
                                  child: ListTile(
                                    title: Text(
                                      song['song_name'] ?? '未知歌曲',
                                      style:
                                          const TextStyle(color: Colors.white),
                                    ),
                                    subtitle: Text(
                                      '歌手: ${song['artist'] ?? '未知歌手'}',
                                      style:
                                          const TextStyle(color: Colors.white),
                                    ),
                                    trailing: Image.asset(
                                      () {
                                        if (song['language'] == "台") {
                                          return 'assets/backgrounds/Song_Background_1.png';
                                        } else if (song['language'] == "國") {
                                          return 'assets/backgrounds/Song_Background_2.png';
                                        } else if (song['language'] == "印") {
                                          return 'assets/backgrounds/Song_Background_3.png';
                                        } else {
                                          return 'assets/backgrounds/test.png';
                                        }
                                      }(),
                                      width: 100,
                                      height: 100,
                                    ),
                                    // trailing: Text('流行度: ${song['popularity'] ?? '未知'}',style: TextStyle(color: Colors.white),),
                                    onTap: () async {
                                      final uri = Uri.parse(
                                          'https://www.youtube.com/watch?v=$songUrl');
                                      await launchUrl(uri);
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future getSongName(String songName, String language) async {
    setState(() {
      _isLoading = true;
    });
    String chinese = "RES_CHINESE".tr();
    String taiwanese = "RES_TAIWANESE".tr();
    String indonesian = "RES_INDONESIAN".tr();
    String english = "RES_ENGLISH".tr();
    if (language.tr() == chinese) {
      language = 'MA';
    } else if (language.tr() == taiwanese) {
      language = 'TA';
    } else if (language.tr() == english) {
      language = '';
    } else if (language.tr() == indonesian) {
      language = 'IND';
    } else {
      language = '';
    }

    final url = Uri.parse('http://140.116.245.149:8862/get_similar_song');
    await Future.delayed(const Duration(milliseconds: 1000));
    try {
      final response = await http
          .post(url,
              headers: {"Content-Type": "application/json"},
              body: json.encode({
                'song_name': songName,
                'language_code': language,
              }))
          .timeout(const Duration(seconds: 3), onTimeout: () {
        return http.Response("Request Time Out", 404);
      });
      setState(() {
        _isLoading = false;
      });
      if (response.statusCode == 200) {
        // 成功，解析返回的数据
        final data = jsonDecode(response.body);
        print('歌曲相關資訊: $data');
        print(data.runtimeType);
        setState(() {
          _notFound = !data.isNotEmpty ? true : false;
        });
        return data;
      } else {
        // 失败，处理错误
        final error = jsonDecode(response.body);
        print('錯誤: ${error['error']}');
        // ignore: use_build_context_synchronously
      }
    } catch (e) {
      print('请求错误: $e');
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: Colors.red[50],
            title: Text('RES_SEARCH_STT_FAIL_TITLE'.tr(),
                style: const TextStyle(color: Colors.red)),
            content: Text('STT_TIMEOUT'.tr(),
                style: const TextStyle(color: Colors.red)),
            actions: <Widget>[
              TextButton(
                child: const Text('OK', style: TextStyle(color: Colors.red)),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
      return [];
    }
  }
}
