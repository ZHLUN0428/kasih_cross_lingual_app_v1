import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '/homePage/home_page.dart';
import '../control_page_index.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TranslateMainPage extends StatefulWidget {
  final IndexControl currentPage;
  const TranslateMainPage({super.key, required this.currentPage});
  @override
  State<TranslateMainPage> createState() => _TranslateMainPageState();
}

class _TranslateMainPageState extends State<TranslateMainPage> {
  final TextEditingController textTranslateTextController = TextEditingController();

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
            margin  : EdgeInsets.only(left: 20.0.w, right: 20.0.w),
            child: Column(
              children: <Widget>[
                //language translate icon
                Card(
                  child: Container(
                    margin: const EdgeInsets.only(top: 10),
                    alignment: Alignment.center,
                    color: Colors.amber,
                    width: double.infinity,
                    height: MediaQuery.of(context).size.height * 0.05,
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
                      contentPadding: EdgeInsets.only(top:30.0,left:10.0),
                    ),
                    style:const TextStyle(fontSize: 24.0),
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
                      color: Colors.pink[50],
                    ),
                    child:ListView(
                      children:<Widget>[
                        Container(
                          color:Colors.red,
                        ),
                        Container(
                          color:Colors.blue,
                        ),
                        Container(
                          color:Colors.amberAccent,
                        ),
                      ],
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


