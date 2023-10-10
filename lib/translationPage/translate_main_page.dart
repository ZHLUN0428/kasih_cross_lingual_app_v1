import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/translationPage/mi2sApis/translate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controls/control_page_and_auth.dart';
import 'translate_history_page.dart';
import 'mi2sApis/translate.dart';

class TranslationRecord {
  final String input;
  String translatedText;
  final String sourceLanguage;
  final String targetLanguage;
  bool isStarred;

  TranslationRecord({
    required this.input,
    required this.translatedText,
    required this.sourceLanguage,
    required this.targetLanguage,
    this.isStarred = false,
  });
}

//用來儲存使用者輸入的歷史紀錄
// TODO: 需要另外找一個方法把 history 記下
List<TranslationRecord> translationHistory = [];

//initial dropdown_menu content,left right list are both same
const List<String> leftList = <String>[
  'Indonesian',
  'Chinese',
  'Taiwanese',
  'English'
];
String? globalTranslatedText;
bool istranslating = false;

class TranslateMainPage extends StatefulWidget {
  final IndexControl currentPage;
  const TranslateMainPage({super.key, required this.currentPage});
  @override
  State<TranslateMainPage> createState() => _TranslateMainPageState();
}

class _TranslateMainPageState extends State<TranslateMainPage> {
  final textTranslateTextController = TextEditingController();
  Future<String?>? translatedtext;
  FocusNode focusnode = FocusNode();
  String bottomTranslatedText = "";
  List<String> userinputlist = [];
  List<bool> staricon = [];
  String selectedLanguage = 'English';
  String rightSelectedLanguage = 'Chinese';
  bool isIconGradle = false;

  //use to change the star icon state
  void togglestarIcon(
    int index,
  ) {
    setState(() {
      translationHistory[index].isStarred =
          !translationHistory[index].isStarred;
    });
  }

  //use to change the language
  void swapLanguage() {
    setState(() {
      final tempLanguage = selectedLanguage;
      selectedLanguage = rightSelectedLanguage;
      rightSelectedLanguage = tempLanguage;
    });
  }

  @override
  void initState() {
    super.initState();
    String temp = textTranslateTextController.text;
  }

  //將輸入丟進translate function 做翻譯
  Future<String> translatefun(String input) async {
    String? tempTranslated;
    if (selectedLanguage == rightSelectedLanguage) {
      tempTranslated = "";
    } else {
      tempTranslated =
          await translate(input, selectedLanguage, rightSelectedLanguage);
      textTranslateTextController.clear();
      if (tempTranslated != null) {
        TranslationRecord translationRecord = TranslationRecord(
          input: input,
          translatedText: tempTranslated ?? '',
          sourceLanguage: selectedLanguage,
          targetLanguage: rightSelectedLanguage,
        );

        translationHistory.add(translationRecord);
      }
    }
    return tempTranslated;
  }

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;

    final double TranslateTextMargin = contextWidth * 0.05;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        // 觸摸收起鍵盤
        // TODO 在這邊翻譯
        // print(textTranslateTextController.text);
        // FocusScope.of(context).requestFocus(FocusNode());
      },
      child: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.only(left: 20.0.w, right: 20.0.w),
          child: Column(
            children: <Widget>[
              //language translate icon
              Card(
                elevation: 0,
                child: Container(
                  margin: const EdgeInsets.only(top: 10),
                  alignment: Alignment.center,
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.05,
                  child: Row(
                    children: <Widget>[
                      //左邊下拉式選單
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: DropdownButton<String>(
                            value: selectedLanguage,
                            onChanged: (String? newValue) {
                              setState(() {
                                selectedLanguage = newValue!;
                              });
                            },
                            items: leftList.map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            //let the dropdown_menu title border transparent
                            underline: Container(
                              decoration: const BoxDecoration(
                                border: Border(
                                    bottom:
                                        BorderSide(color: Colors.transparent)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.compare_arrows_sharp),
                        onPressed: swapLanguage,
                      ),
                      //右邊下拉式選單
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: DropdownButton<String>(
                            value: rightSelectedLanguage,
                            onChanged: (String? newValue) {
                              setState(() {
                                rightSelectedLanguage = newValue!;
                              });
                            },
                            items: leftList.map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            //let the dropdown_menu title border transparent
                            underline: Container(
                              decoration: const BoxDecoration(
                                border: Border(
                                    bottom:
                                        BorderSide(color: Colors.transparent)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              //Enter Text here
              Container(
                // alignment:Alignment.center,
                margin: const EdgeInsets.only(top: 10),
                width: double.infinity,
                height: 230.0.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.0),
                  color: Colors.grey[300],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 8.0),
                        child: Text(
                          selectedLanguage,
                          style: const TextStyle(
                              fontSize: 16.0, color: Colors.red),
                        )),
                    TextField(
                      controller: textTranslateTextController,
                      decoration: const InputDecoration(
                        hintText: 'Enter Text here...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.only(left: 15.0),
                      ),
                      style: const TextStyle(fontSize: 16.0),
                      focusNode: focusnode,
                      onSubmitted: (ui) async {
                        await translatefun(ui).then((value) {
                          bottomTranslatedText = value.toString();
                        });
                        // 讓他留在上面
                        textTranslateTextController.text = ui;
                        refresh();
                      },
                    ),
                    Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 8.0),
                        child: Text(
                          rightSelectedLanguage,
                          style: const TextStyle(
                              fontSize: 16.0, color: Colors.red),
                        )),
                    // 重新更改成，如果有翻譯的話，就會在這邊呈現，字串初始化會在 build method 中實現，所以不用擔心刪除字串
                    Container(
                        margin: EdgeInsets.only(left: TranslateTextMargin),
                        child: Text(bottomTranslatedText))
                  ],
                ),
              ),
              //Translate History
              Container(
                margin: EdgeInsets.only(top: 20.0.h),
                child: Row(
                  children: <Widget>[
                    const Text(
                      'Translate History',
                      style: TextStyle(fontSize: 20),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.schedule),
                      onPressed: () {
                        Widget itemHolder = TranslateHistoryPage(
                          translationHistory: translationHistory,
                          currentPage: widget.currentPage,
                        );
                        widget.currentPage.pagePush(context.widget, itemHolder);
                      },
                    ),
                  ],
                ),
              ),
              //Translation history listview
              Container(
                alignment: Alignment.center,
                child: Container(
                  margin: EdgeInsets.only(top: 20.0.h),
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.35,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: ListView.builder(
                      itemCount: translationHistory.length,
                      itemBuilder: (BuildContext context, int index) {
                        if (staricon.length <= index) {
                          staricon.add(false);
                        }
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 16.0),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            child: ListTile(
                              title: Text(
                                translationHistory[index].input,
                                textAlign: TextAlign.start,
                              ),
                              subtitle: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      translationHistory[index].translatedText,
                                      style: const TextStyle(
                                        fontSize: 16.0,
                                        color: Colors.black,
                                        // fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(Icons.volume_up),
                                    onPressed: () {},
                                  ),
                                  IconButton(
                                    icon: staricon[index]
                                        ? const Icon(Icons.grade_sharp)
                                        : const Icon(Icons.grade_outlined),
                                    onPressed: () {
                                      togglestarIcon(index);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  refresh() {
    setState(() {});
  }
}
