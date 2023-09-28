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
  late List<DropdownMenuEntry<String>> languageSet;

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
                    margin: EdgeInsets.only(top: 40.0.h),
                    height: dropDownMenuHeight,
                    child: DropdownMenu(
                      // controller: , // TODO
                      width: 352.0.w,
                      inputDecorationTheme: InputDecorationTheme(),
                      dropdownMenuEntries: languageSet,
                      onSelected: (value) {
                        print(); // TODO
                      },
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(top: 40.0.h),
                    height: dropDownMenuHeight,
                    child: Placeholder(),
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

  List<DropdownMenuEntry<String>> _buildLanguageSet() {
    return [
      DropdownMenuEntry<String>(
        value: "TRANS_LANGUAGE_IDN".tr(),
        label: "TRANS_LANGUAGE_IDN".tr(),
      ),
      DropdownMenuEntry<String>(
        value: "TRANS_LANGUAGE_EN".tr(),
        label: "TRANS_LANGUAGE_EN".tr(),
      ),
      DropdownMenuEntry<String>(
        value: "TRANS_LANGUAGE_ZH".tr(),
        label: "TRANS_LANGUAGE_ZH".tr(),
      ),
      DropdownMenuEntry<String>(
        value: "TRANS_LANGUAGE_TAI".tr(),
        label: "TRANS_LANGUAGE_TAI".tr(),
      ),
    ];
  }
}
