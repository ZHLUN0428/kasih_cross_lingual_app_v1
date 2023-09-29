import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart'; // 用來調整高度
import 'package:circle_flags/circle_flags.dart'; // 圓形的國旗

import '../control_page_index.dart';

class SetConfigPage extends StatefulWidget {
  final IndexControl currentPage;
  const SetConfigPage({super.key, required this.currentPage});

  @override
  State<SetConfigPage> createState() => _SetConfigPageState();
}

class _SetConfigPageState extends State<SetConfigPage> {
  late Widget widgetHolder;
  final double leftRightMargin = 30.0.w;

  @override
  void initState() {
    super.initState();
    // widgetHolder = SetLanguagePage();
    widgetHolder = configPage(context);
  }

  // 這邊找個方式讀取
  @override
  Widget build(BuildContext context) {
    return widgetHolder;
  }

  Widget configPage(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
          top: 30.0.h, left: leftRightMargin, right: leftRightMargin),
      child: Column(
        children: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[100]),
            onPressed: () {
              widgetHolder = SetLanguagePage(currentPage: widget.currentPage);
              widget.currentPage.pagePush(SetConfigPage(
                currentPage: widget.currentPage,
              )); // 在這行就會自動 setstate 所以不需要特別弄
            }, // 這裡進入設定頁面
            child: Container(
                height: 80.h,
                padding: EdgeInsets.only(top: 10.h, bottom: 10.h),
                child: Row(
                  children: [
                    Container(
                      margin: EdgeInsets.only(right: 28.w),
                      width: 24.w,
                      child: const Icon(
                        Icons.language_rounded,
                        color: Colors.black54,
                        size: 40,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        "ACC_HOME_LANG_BTN".tr(),
                        style:
                            TextStyle(fontSize: 28.sp, color: Colors.black54),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 16.w),
                      width: 24.w,
                      child: const Icon(
                        Icons.arrow_right,
                        color: Colors.black54,
                        size: 40,
                      ),
                    ),
                  ],
                )),
          )
        ],
      ),
    );
  }
}

class ConfigPage extends StatefulWidget {
  final IndexControl currentPage;
  const ConfigPage({super.key, required this.currentPage});

  @override
  State<ConfigPage> createState() => _ConfigPageState();
}

class _ConfigPageState extends State<ConfigPage> {
  late Widget widgetHolder;
  final double leftRightMargin = 30.0.w;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
          top: 30.0.h, left: leftRightMargin, right: leftRightMargin),
      child: Column(
        children: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[100]),
            onPressed: () {
              setState(() {
                widget.currentPage.pagePush(context.widget);
                widgetHolder = SetLanguagePage(currentPage: widget.currentPage);
              });
            }, // 這裡進入設定頁面
            child: Container(
                height: 80.h,
                padding: EdgeInsets.only(top: 10.h, bottom: 10.h),
                child: Row(
                  children: [
                    Container(
                      margin: EdgeInsets.only(right: 28.w),
                      width: 24.w,
                      child: const Icon(
                        Icons.language_rounded,
                        color: Colors.black54,
                        size: 40,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        "ACC_HOME_LANG_BTN".tr(),
                        style:
                            TextStyle(fontSize: 28.sp, color: Colors.black54),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 16.w),
                      width: 24.w,
                      child: const Icon(
                        Icons.arrow_right,
                        color: Colors.black54,
                        size: 40,
                      ),
                    ),
                  ],
                )),
          )
        ],
      ),
    );
  }
}

class SetLanguagePage extends StatefulWidget {
  final IndexControl currentPage;
  const SetLanguagePage({super.key, required this.currentPage});

  @override
  State<SetLanguagePage> createState() => _SetLanguagePageState();
}

class _SetLanguagePageState extends State<SetLanguagePage> {
  late Widget widgetHolder;
  final double leftRightMargin = 30.0.w;

  var _currentLanguageSelection = '';

  final List<String> languages = [
    "TRANS_LANGUAGE_ZH".tr(),
    "TRANS_LANGUAGE_IDN".tr(),
    "TRANS_LANGUAGE_EN".tr()
  ];

  final List<String> languageFlags = ['tw', 'id', 'us'];
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
          top: 30.0.h, left: leftRightMargin, right: leftRightMargin),
      child: Column(children: [
        Container(
          alignment: Alignment.centerLeft,
          margin: EdgeInsets.only(bottom: 20.0.h),
          child: Text(
            "ACC_HOME_LANG_BTN".tr(),
            style: TextStyle(fontSize: 20.sp),
          ),
        ),
        Expanded(
            child: ListView.separated(
                controller: ScrollController(),
                separatorBuilder: (_, __) => SizedBox(height: 10.0.h),
                itemCount: languages.length,
                itemBuilder: (context, index) {
                  return RadioListTile(
                    selected: true,
                    controlAffinity: ListTileControlAffinity.trailing,
                    // value: languages[index],
                    value: languages[index],
                    groupValue: _currentLanguageSelection,
                    title: Row(
                      children: [
                        Container(
                            margin: EdgeInsets.only(right: 28.w),
                            width: 24.w,
                            child: CircleFlag(
                              languageFlags[index],
                              size: 24,
                            )),
                        Expanded(
                          child: Text(
                            languages[index],
                            style: TextStyle(
                                fontSize: 18.sp, color: Colors.black54),
                          ),
                        ),
                      ],
                    ),
                    onChanged: (value) {
                      setState(() {
                        _currentLanguageSelection = value.toString();
                      });
                    },
                  );
                }))
      ]),
    );
  }
}
