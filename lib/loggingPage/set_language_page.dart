import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';

class SetLanguagePage extends StatefulWidget {
  const SetLanguagePage({super.key});

  @override
  State<SetLanguagePage> createState() => _SetLanguagePageState();
}

class _SetLanguagePageState extends State<SetLanguagePage> {
  final double loggingBottomHeight = 551.0.h;
  final double leftRightMargin = 30.0.w;
  final double dropDownMenuHeight = 60.0.h;
  late List<DropdownMenuItem<String>> languageSet;
  final origMenuController = TextEditingController();
  final transMenuController = TextEditingController();

  Color loggingTextColor = Colors.red;
  @override
  void initState() {
    super.initState();
    languageSet = _buildLanguageSet();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 找不到更好的寫法了
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        toolbarHeight: 0,
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          // 觸摸收起鍵盤
          FocusScope.of(context).requestFocus(FocusNode());
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 上面的物体
            Positioned(
              top: 0, // 距离顶部的距离
              child: Container(
                width: 421.0.w, //? 设定宽度
                height: 400.0.h, // 设定高度
                color: Colors.red,
              ),
            ),

            // 下面的物体
            Positioned(
                top: 250.0.h,
                width: 421.w,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(40),
                    color: Colors.white,
                  ),
                  child: Column(
                    children: [
                      Container(
                        // 放登入提醒
                        margin: EdgeInsets.only(
                            top: 40.0.h,
                            left: leftRightMargin,
                            right: leftRightMargin),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "LOGIN_SETLANG_SELECT_TITLE".tr(),
                            style: TextStyle(fontSize: 24.sp),
                          ),
                        ),
                      ),
                      Container(
                        // 選擇原始語言
                        alignment: Alignment.topLeft,
                        margin: EdgeInsets.only(
                            top: 40.0.h,
                            left: leftRightMargin,
                            right: leftRightMargin),
                        height: 40.0.h,
                        child: Text(
                          "LOGIN_SETLANG_ORIG_LANG_TXT".tr(),
                          style: TextStyle(fontSize: 18.sp),
                        ),
                      ),
                      Container(
                          margin: EdgeInsets.only(
                              left: leftRightMargin, right: leftRightMargin),
                          height: dropDownMenuHeight,
                          child: DropdownButtonFormField(
                            dropdownColor: const Color(0xFFF2F2F2),
                            elevation: 1,
                            decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.language_rounded)),
                            value: "TRANS_LANGUAGE_IDN".tr(),
                            items: languageSet,
                            onChanged: (_) {
                              // TODO 將這個文字 pass 下去，同時間也要記錄在 cache 中
                            },
                          )),
                      Container(
                        margin: EdgeInsets.only(
                            left: leftRightMargin, right: leftRightMargin),
                        alignment: Alignment.centerLeft,
                        height: 40.0.h,
                        child: Text(
                          "LOGIN_SETLANG_TARG_LANG_TXT".tr(),
                          style: TextStyle(fontSize: 18.sp),
                        ),
                      ),
                      Container(
                          margin: EdgeInsets.only(
                              left: leftRightMargin, right: leftRightMargin),
                          height: dropDownMenuHeight,
                          child: DropdownButtonFormField(
                            elevation: 1,
                            decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.language_rounded)),
                            value: "TRANS_LANGUAGE_TAI".tr(),
                            items: languageSet,
                            onChanged: (_) {
                              // TODO 將這個文字 pass 下去，同時間也要記錄在 cache 中
                            },
                          )),
                      Container(
                        // 登入按鈕
                        margin: EdgeInsets.only(
                            top: 80.0.h,
                            left: leftRightMargin,
                            right: leftRightMargin),
                        height: 56.0.h,
                        child: FilledButton(
                          onPressed: () {
                            // 登入系統坐在這邊，他會 post 到後端比對是否有這個帳號
                            // TODO 要做出 flowchart 中的是否為你的帳號
                          },
                          child: Align(
                            alignment: Alignment.center,
                            child: Text(
                              "LOGIN_CONTINUE_TXT".tr(),
                              style: TextStyle(fontSize: 20.sp),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(top: 6.0.h),
                        child: Text(
                          "LOGIN_SKIP_TXT".tr(),
                          style: TextStyle(
                              color: Colors.red,
                              decoration: TextDecoration.underline,
                              fontSize: 15.sp),
                        ),
                      )
                    ],
                  ),
                )),
          ],
        ),
      ),
      bottomNavigationBar: const BottomAppBar(),
    );
  }

  List<DropdownMenuItem<String>> _buildLanguageSet() {
    return [
      DropdownMenuItem<String>(
          value: "TRANS_LANGUAGE_IDN".tr(),
          child: Text(
            "TRANS_LANGUAGE_IDN".tr(),
          )),
      DropdownMenuItem<String>(
          value: "TRANS_LANGUAGE_EN".tr(),
          child: Text(
            "TRANS_LANGUAGE_EN".tr(),
          )),
      DropdownMenuItem<String>(
          value: "TRANS_LANGUAGE_ZH".tr(),
          child: Text(
            "TRANS_LANGUAGE_ZH".tr(),
          )),
      DropdownMenuItem<String>(
          value: "TRANS_LANGUAGE_TAI".tr(),
          child: Text(
            "TRANS_LANGUAGE_TAI".tr(),
          )),
    ];
  }
}
