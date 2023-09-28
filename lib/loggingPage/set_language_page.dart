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

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    languageSet = _buildLanguageSet();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        // 觸摸收起鍵盤
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: Scaffold(
        // 為了讓底下有操作空間，這邊必須要用一個空的 appbar
        appBar: AppBar(
          toolbarHeight: 0,
        ),
        // 為了防止被鍵盤擋掉輸入
        // 所以使用 SingleChildScrollView 跟 ClampingScrollPhysics
        body: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(children: [
            // 從上往下為
            // 1. 放置圖片、Logo 區
            // TODO 把他們給的圖片放上去
            SizedBox(height: 225.0.h, child: Placeholder()),
            SizedBox(
              height: loggingBottomHeight,
              child: Container(
                margin: EdgeInsets.only(
                    left: leftRightMargin, right: leftRightMargin),
                child: Column(children: [
                  Container(
                    alignment: Alignment.centerLeft,
                    margin: EdgeInsets.only(top: 46.0.h),
                    child: Text(
                      "LOGIN_SETLANG_SELECT_TITLE".tr(),
                      style: TextStyle(fontSize: 24.sp),
                    ),
                  ),
                  Container(
                    alignment: Alignment.centerLeft,
                    margin: EdgeInsets.only(top: 40.0.h),
                    child: Text(
                      "LOGIN_SETLANG_ORIG_LANG_TXT".tr(),
                      style: TextStyle(fontSize: 18.sp),
                    ),
                  ),
                  Container(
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
                    alignment: Alignment.centerLeft,
                    margin: EdgeInsets.only(top: 40.0.h),
                    child: Text(
                      "LOGIN_SETLANG_ORIG_LANG_TXT".tr(),
                      style: TextStyle(fontSize: 18.sp),
                    ),
                  ),
                  SizedBox(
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
                    margin: EdgeInsets.only(top: 100.0.h),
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
                          fontSize: 14.sp),
                    ),
                  )
                ]),
              ),
            ),
          ]),
        ),
        // 為了讓底下有操作空間，這邊必須要用一個空的 appbar
        bottomNavigationBar: const BottomAppBar(),
      ),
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
