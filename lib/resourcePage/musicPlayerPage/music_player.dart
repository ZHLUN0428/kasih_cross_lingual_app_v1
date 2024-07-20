import 'dart:core';
import 'dart:io';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kasih_cross_lingual_app/controls/control_audio_transHistory.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:record/record.dart';
import 'package:kasih_cross_lingual_app/controls/control_page_and_auth.dart';

class MusicPlayer extends StatefulWidget {
  const MusicPlayer({Key? key}) : super(key: key);

  @override
  State<MusicPlayer> createState() => _song_pageState();
}

class _song_pageState extends State<MusicPlayer> {
  String currentLanguage = '國語';
  List<String> dropdownItem = ['國語', '台語', '客語', '印尼語'];
  List<Map<String, String>> youtubeLinks = [];
  String inputSongName = "";
  TextEditingController textEditingController = TextEditingController();
  bool isRecord = false;
  late AudioPlayRecordController audioController;
  AudioEncoder encoder = AudioEncoder.wav;
  String base64String = "";

  Future<List<Map<String, String>>> searchYoutubeVideo(String songName, String apiKey) async {
    final response = await http.get(
      Uri.parse('https://www.googleapis.com/youtube/v3/search?part=snippet&q=$songName&type=video&key=$apiKey'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final items = data['items'];

      if (items != null && items.isNotEmpty) {
        List<Map<String, String>> videoDetails = [];
        for (var item in items) {
          final videoId = item['id']['videoId'];
          final title = item['snippet']['title'];
          videoDetails.add({
            'title': title,
            'url': 'https://www.youtube.com/watch?v=$videoId',
          });
          if (videoDetails.length == 10) break; // 只返回前10个视频链接
        }
        return videoDetails;
      }
    }
    return []; // 返回空列表表示未找到相关视频
  }

  @override
  void initState() {
    super.initState();
    if (Platform.isIOS) {
      encoder = AudioEncoder.pcm16bit;
    } else {
      encoder = AudioEncoder.wav;
    }
  }

  @override
  Widget build(BuildContext context) {
    final record = Record();
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        toolbarHeight: MediaQuery.of(context).size.height*0.08,
        flexibleSpace: Container(
            margin: EdgeInsets.only(top: contextHeight * 0.02),
            child: Container(
                alignment: Alignment.center,
                child: const Image(
                    image: AssetImage(
                        "assets/backgrounds/Home_KasihLogo.png"))
              //judge if currentPage.getCurrentPage is 1,and if is page 1 add iconbutton
            )),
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
              const Text(
                "這裡提供點歌功能",
                style: TextStyle(fontSize: 24.0),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.02),
              DropdownButton<String>(
                value: currentLanguage,
                onChanged: (String? newValue) {
                  setState(() {
                    currentLanguage = newValue!;
                    print("currentLanguage : $currentLanguage");
                  });
                },
                items: dropdownItem.map((String item) {
                  return DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.03),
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
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: TextField(
                          controller: textEditingController,
                          decoration: const InputDecoration(
                            hintText: "輸入文字",
                            border: InputBorder.none,
                          ),
                          onSubmitted: (value) async {
                            FocusManager.instance.primaryFocus?.unfocus();
                            inputSongName = value;
                            if (inputSongName.isNotEmpty) {
                              String apiKey = 'AIzaSyDpwZwvyId_7CeqjgtY_vd0ReNFSLPCBNg';
                              List<Map<String, String>> links = await searchYoutubeVideo(inputSongName, apiKey);

                              setState(() {
                                youtubeLinks = links;
                              });
                              //以下是驗證回傳網址，判斷用
                              if (youtubeLinks.isNotEmpty) {
                                print("Success : $youtubeLinks");
                              } else {
                                print("Cannot find youtubelink");
                              }
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: MediaQuery.of(context).size.width * 0.01),
                  ElevatedButton(
                    onPressed: () async {
                      if (isRecord == false) {
                        setState(() {
                          isRecord = true;
                        });
                        if (await record.hasPermission()) {
                          Directory tempDir = await getTemporaryDirectory();
                          audioController.setAudioPath('${tempDir.path}/record/output.wav');
                          debugPrint(audioController.getCurrentAudioPath());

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
                        setState(() {
                          isRecord = false;
                        });
                        await record.stop();
                      }
                    },
                    child: Icon(
                      Icons.record_voice_over,
                      color: isRecord ? Colors.red : Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 10.0),
                ],
              ),
              const SizedBox(height: 30.0),
              Container(
                alignment: Alignment.center,
                child: Container(
                  margin: EdgeInsets.only(
                      left: MediaQuery.of(context).size.width * 0.03,
                      right: MediaQuery.of(context).size.width * 0.03),
                  height: MediaQuery.of(context).size.height * 0.5,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: ListView.separated(
                    separatorBuilder: (context, index) => SizedBox(
                      height: MediaQuery.of(context).size.height * 0.01,
                    ),
                    itemCount: youtubeLinks.length,
                    itemBuilder: (context, index) {
                      return Card(
                        child: ListTile(
                          title: Text(youtubeLinks[index]['title']!),
                          subtitle: Text(youtubeLinks[index]['url']!),
                          onTap: () async {
                            final uri = Uri.parse(youtubeLinks[index]['url']!);
                            print("uri $uri");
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
}
