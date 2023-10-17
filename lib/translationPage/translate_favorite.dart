import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gzx_dropdown_menu/gzx_dropdown_menu.dart';
import '../translation_record.dart';
import '/homePage/home_page.dart';
import '../control_page_and_auth.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:gzx_dropdown_menu/gzx_dropdown_menu.dart';
import 'translate_main_page.dart';
import 'package:flutter/foundation.dart';


class FavoritePage extends StatefulWidget{
  final List<TranslationRecord> translationHistory;
  final String? translatedText = globalTranslatedText;
  final List<bool> staricon;
  FavoritePage({super.key,required this.translationHistory, required this.staricon});
  // const FavoritePage({super.key});
  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage>{
  final TextEditingController textTranslateTextController = TextEditingController();

  @override
  void initState(){
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    print('Translation History :${widget.translationHistory}');
    print('Star icon:${widget.staricon}');
    return Scaffold(
        appBar:AppBar(
          title: const Text('Translate'),
          centerTitle:true,
        ),
      body: Column(
        children: <Widget>[
          // Container(
          //   margin: const EdgeInsets.only(top: 20.0, left: 10.0),
          //   alignment: Alignment.centerLeft,
          //   child: const Text(
          //     'Translate History',
          //     style: TextStyle(
          //       fontSize: 24.0,
          //     ),
          //   ),
          // ),
          SingleChildScrollView(
            child: Container(
              alignment: Alignment.center,
              child: Container(
                margin: EdgeInsets.only(top: 20.0.h),
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: ListView.builder(
                    itemCount: widget.translationHistory.length,
                    itemBuilder: (BuildContext context, int index) {
                      TranslationRecord record = widget.translationHistory[index];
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
                              record.input,
                              textAlign: TextAlign.start,
                            ),
                            subtitle: Row(
                              children: <Widget>[
                                Text(
                                  record.translatedText,
                                  textAlign: TextAlign.start,
                                  style: const TextStyle(
                                      fontSize: 16.0,
                                      color: Colors.black),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.volume_up),
                                  onPressed: () {},
                                ),
                                IconButton(
                                  icon: const Icon(Icons.content_copy_outlined),
                                  onPressed: () {},
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () {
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
          ),
        ],
      ),
    );
  }
}