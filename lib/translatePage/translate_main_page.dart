import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gzx_dropdown_menu/gzx_dropdown_menu.dart';
import '/homePage/home_page.dart';
import '../control_page_and_auth.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:gzx_dropdown_menu/gzx_dropdown_menu.dart';

//initial dropdown_menu content
const List<String> leftList = <String>[
  'Taiwanese',
  'Indonisiam',
  'English',
  'Indonesian'
];
const List<String> translatehistory = <String>[
  'translate1',
  'translate2',
  'translate3',
  '4',
  '5'
];

class TranslateMainPage extends StatefulWidget {
  final IndexControl currentPage;
  const TranslateMainPage({super.key, required this.currentPage});
  @override
  State<TranslateMainPage> createState() => _TranslateMainPageState();
}

class _TranslateMainPageState extends State<TranslateMainPage> {
  final TextEditingController textTranslateTextController =
      TextEditingController();
  String selectedLanguage = 'Taiwanese';
  String rightSelectedLanguage = 'English';

  void swapLanguage() {
    setState(() {
      final tempLanguage = selectedLanguage;
      selectedLanguage = rightSelectedLanguage;
      rightSelectedLanguage = tempLanguage;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // TextTranslateExtension
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        // 觸摸收起鍵盤
        // TODO 在這邊翻譯
        print(textTranslateTextController.text);
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: Scaffold(
        body: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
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
                                      bottom: BorderSide(
                                          color: Colors.transparent)),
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
                  child: TextField(
                    controller: textTranslateTextController,
                    decoration: const InputDecoration(
                      hintText: 'Enter Text here...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.only(top: 30.0, left: 10.0),
                    ),
                    style: const TextStyle(fontSize: 24.0),
                  ),
                ),
                //Translate History
                Container(
                  margin: EdgeInsets.only(top: 30.0.h),
                  child: Row(
                    children: <Widget>[
                      const Text(
                        'Translate History',
                        style: TextStyle(fontSize: 20),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.schedule),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
                //Recent Translation history
                Container(
                  alignment: Alignment.center,
                  child: Container(
                    margin: EdgeInsets.only(top: 20.0.h),
                    width: double.infinity,
                    height: MediaQuery.of(context).size.height * 0.4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: ListView.builder(
                      itemCount: translatehistory.length,
                      itemBuilder: (BuildContext context, int index) {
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
                                translatehistory[index],
                                textAlign: TextAlign.start,
                              ),
                              subtitle: const Text(
                                'xsddd',
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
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
      ),
    );
  }
}
