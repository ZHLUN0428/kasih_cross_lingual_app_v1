import 'package:assorted_layout_widgets/assorted_layout_widgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gzx_dropdown_menu/gzx_dropdown_menu.dart';
import 'package:kasih_cross_lingual_app/home_scaffold_page.dart';
import 'package:kasih_cross_lingual_app/translationPage/mi2sApis/translate.dart';
import 'package:kasih_cross_lingual_app/translationPage/translate_favorite.dart';
import 'package:kasih_cross_lingual_app/translationPage/translate_main_page.dart';
import '/homePage/home_page.dart';
import '../control_page_and_auth.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:gzx_dropdown_menu/gzx_dropdown_menu.dart';
import 'translate_history_page.dart';
import 'mi2sApis/translate.dart';
import 'package:kasih_cross_lingual_app/translation_record.dart';


//initial dropdown_menu content,left right list are both same
const List<String> leftList = <String>[
  'Indonesian',
  'Chinese',
  'Taiwanese',
  'English'
];
String? globalTranslatedText;

class TranslateMainPage extends StatefulWidget {
  late IndexControl currentPage;
  TranslateMainPage({super.key, required this.currentPage});
  @override
  State<TranslateMainPage> createState() => _TranslateMainPageState();
}

class _TranslateMainPageState extends State<TranslateMainPage> {
  final TextEditingController textTranslateTextController =
      TextEditingController();
  Future<String?>? translatedtext;
  FocusNode focusnode = FocusNode();

  //用來儲存使用者輸入的歷史紀錄
  List<String> userinputlist = [];

  String selectedLanguage = 'English';
  String rightSelectedLanguage = 'Chinese';
  bool isIconGradle = false;

  //use to change the star icon state
  void togglestarIcon(int index) {
    setState(() {
    widget.currentPage.staricon[index] =
          !widget.currentPage.staricon[index];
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
    setState(() {});
  }

  //將輸入丟進translate function 做翻譯
  void translatefun(String input) async {
    if(input.isEmpty){
      return;
    }
    String tempTranslated;
    if (selectedLanguage == rightSelectedLanguage) {
      tempTranslated = "";
    } else {
      tempTranslated = await translate(input, selectedLanguage, rightSelectedLanguage);
      textTranslateTextController.clear();
      if(tempTranslated!=null){
        TranslationRecord translationRecord = TranslationRecord(
          input: input,
          translatedText: tempTranslated?? '',
          sourceLanguage: selectedLanguage,
          targetLanguage: rightSelectedLanguage,
        );
        widget.currentPage.pushTranslationHistory(translationRecord);
      }
    }
  }
  // void maintofavorite(BuildContext context) async {
  //   await Navigator.of(context).push(
  //     MaterialPageRoute(
  //         builder: (context){
  //           return FavoritePage();
  //         },
  //     ),
  //   );
  // }
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        // 觸摸收起鍵盤
        // TODO 在這邊翻譯
        // print(textTranslateTextController.text);
        // FocusScope.of(context).requestFocus(FocusNode());
      },
      child: Scaffold(
        body: SingleChildScrollView(
          child: Container(
            margin: EdgeInsets.only(left: 20.0.w, right: 20.0.w),
            child: Column(
              children: <Widget>[
                //language translate icon
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.05,
                  //可對dropdown下拉式選單調整字體大小顏色.....
                  // decoration: BoxDecoration(
                  //   color:Colors.black,
                  // ),
                  child: Row(
                    children: <Widget>[
                      //左邊下拉式選單
                      Expanded(
                        child: Align(
                          alignment: Alignment.center,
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
                                    bottom: BorderSide(
                                        color: Colors.transparent)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.sync_alt),
                        onPressed: swapLanguage,
                      ),
                      //右邊下拉式選單
                      Expanded(
                        child: Align(
                          alignment: Alignment.center,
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
                                    bottom: BorderSide(
                                        color: Colors.transparent)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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
                        // onEditingComplete: (){
                        //   final input = textTranslateTextController.text;
                        //   if(input.isNotEmpty){
                        //     translatefun(input);
                        //   }
                        // },
                        onSubmitted: (String ui){
                          if(ui!=null){
                            translatefun(ui);
                          }
                        },
                        focusNode: focusnode,
                      ),
                      Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8.0),
                          child: Text(
                            rightSelectedLanguage,
                            style: const TextStyle(
                                fontSize: 16.0, color: Colors.red),
                          )),
                      //chat_gpt said
                      FutureBuilder<String?>(
                        future: translatedtext,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            // 正在加载翻译结果
                            return const CircularProgressIndicator();
                          } else if (snapshot.hasError) {
                            // 加载出错
                            return Text('Error: ${snapshot.error}');
                          } else {
                            // 显示翻译结果
                            return Container(
                              margin: const EdgeInsets.only(left: 15.0),
                              child: Text(
                                snapshot.data ?? '', // 注意此处使用 ?? '' 来处理 null 值
                                style: const TextStyle(
                                  fontSize: 16.0,
                                ),
                              ),
                            );
                          }
                        },
                      ),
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
                          Navigator.of(context)
                              .push(
                            MaterialPageRoute(
                                builder: (context) =>
                                    TranslateHistoryPage(translationHistory:widget.currentPage.translationHistory)),
                          )
                              .then((value) {
                            //if (value == true) {
                              setState(() {});
                            //}
                          });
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
                    height: MediaQuery.of(context).size.height * 0.33,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: ListView.builder(
                        itemCount: widget.currentPage.translationHistory.length,
                        itemBuilder: (BuildContext context, int index) {
                          if (widget.currentPage.staricon.length <= index) {
                            widget.currentPage.pushStarIcon(false);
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
                                  widget.currentPage.translationHistory[index].input,
                                  textAlign: TextAlign.start,
                                ),
                                subtitle: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        widget.currentPage.translationHistory[index].translatedText,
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
                                      onPressed: () {

                                      },
                                    ),
                                    IconButton(
                                      icon: widget.currentPage.staricon[index]
                                          ? const Icon(Icons.grade_sharp)
                                          : const Icon(Icons.grade_outlined),
                                      onPressed: () {
                                        print("press star");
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
      ),
    );
  }
}
