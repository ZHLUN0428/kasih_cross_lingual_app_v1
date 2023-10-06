import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gzx_dropdown_menu/gzx_dropdown_menu.dart';
import '/homePage/home_page.dart';
import '../control_page_and_auth.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:gzx_dropdown_menu/gzx_dropdown_menu.dart';
import 'translate_main_page.dart';
import 'package:flutter/foundation.dart';

const List<String> dropDownList = <String>[
  'Indonesian',
  'Chinese',
  'Taiwanese',
  'English',
];
class RecordPage extends StatefulWidget{

  const RecordPage({super.key});
  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage>{
  final TextEditingController textTranslateTextController = TextEditingController();

  @override
  void initState(){
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:AppBar(
        title: const Text('Translate'),
      ),
      body:Column(
        children: <Widget>[
          Container(
            margin: const EdgeInsets.only(top: 10),
            alignment: Alignment.center,
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.05,
          ),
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
                      'QAQ',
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
                ),
                Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 8.0),
                    child: Text(
                      'GGG',
                      style: const TextStyle(
                          fontSize: 16.0, color: Colors.red),
                    )),
                //chat_gpt said
              ],
            ),
          ),
        ],
      )
    );
  }
}