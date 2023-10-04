import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 除錯使用
import '../home_scaffold_page.dart';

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
  String fromLanguage = "id";
  String toLanguage = "tai";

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
                            value: "id",
                            items: languageSet,
                            // from Language
                            onChanged: (value) {
                              fromLanguage = value.toString();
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
                            value: "tai",
                            items: languageSet,
                            onChanged: (value) {
                              toLanguage = value.toString();
                            },
                          )),
                      Container(
                        // 繼續按鈕
                        margin: EdgeInsets.only(
                            top: 80.0.h,
                            left: leftRightMargin,
                            right: leftRightMargin),
                        height: 56.0.h,
                        child: FilledButton(
                          onPressed: () async {
                            final navigator = Navigator.of(context);
                            await setPreference();
                            if (navigator.canPop()) {
                              navigator.pop();
                            } else {
                              // 除錯使用
                              navigator.pushReplacement(MaterialPageRoute(
                                  builder: (context) =>
                                      const HomePageScaffold()));
                            }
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
                        child: TextButton(
                          onPressed: () async {
                            // 不選的話直接不理他，使用 id => tai
                            final navigator = Navigator.of(context);
                            await setDefaultPreference();
                            if (navigator.canPop()) {
                              navigator.pop();
                            } else {
                              // 除錯使用
                              navigator.pushReplacement(MaterialPageRoute(
                                  builder: (context) =>
                                      const HomePageScaffold()));
                            }
                          },
                          child: Text(
                            "LOGIN_SKIP_TXT".tr(),
                            style: TextStyle(
                                color: Colors.red,
                                decoration: TextDecoration.underline,
                                fontSize: 15.sp),
                          ),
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
          value: "id",
          child: Text(
            "TRANS_LANGUAGE_IDN".tr(),
          )),
      DropdownMenuItem<String>(
          value: "en",
          child: Text(
            "TRANS_LANGUAGE_EN".tr(),
          )),
      DropdownMenuItem<String>(
          value: "zh",
          child: Text(
            "TRANS_LANGUAGE_ZH".tr(),
          )),
      DropdownMenuItem<String>(
          value: "tai",
          child: Text(
            "TRANS_LANGUAGE_TAI".tr(),
          )),
    ];
  }

  // 預設設定 id 到 tai
  Future<void> setDefaultPreference() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('fromLanguage', 'id');
    await prefs.setString('toLanguage', 'tai');

    // 可以添加成功设置的提示或其他操作
  }

  // 使用上面設定好的
  Future<void> setPreference() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('fromLanguage', fromLanguage);
    await prefs.setString('toLanguage', toLanguage);
  }
}
