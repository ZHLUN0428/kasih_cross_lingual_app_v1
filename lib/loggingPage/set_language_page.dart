import 'package:flutter/material.dart';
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
  late List<DropdownMenuItem<String>> languageSet;
  final String backgroundPosition = "assets/backgrounds/";
  String fromLanguage = "id";
  String toLanguage = "tai";
  Color loggingTextColor = Colors.red;
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    final double leftRightMargin = contextWidth * 0.07;
    final double dropDownMenuHeight = contextHeight * 0.07;
    languageSet = _buildLanguageSet();
    return Scaffold(
      // 找不到更好的寫法了
      resizeToAvoidBottomInset: false,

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
            // 上面的物体
            Positioned(
              top: 0, // 距离顶部的距离
              child: Container(
                width: contextWidth, //? 设定宽度
                height: contextHeight * 0.48, // 设定高度

                decoration: BoxDecoration(
                    image: DecorationImage(
                        colorFilter: const ColorFilter.mode(
                            Color.fromARGB(255, 236, 135, 126),
                            BlendMode.color),
                        fit: BoxFit.cover,
                        image: AssetImage(
                            "${backgroundPosition}Login_background.png"))),

                child: Column(
                  children: [
                    Expanded(child: Container()),
                    Image(
                      image: AssetImage("${backgroundPosition}KasihLogo.png"),
                    ),
                    Expanded(
                      child: Container(),
                    )
                  ],
                ),
              ),
            ),

            // 下面的物体
            Positioned(
                top: contextHeight * 0.35,
                width: contextWidth,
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
                            top: contextHeight * 0.05,
                            left: leftRightMargin,
                            right: leftRightMargin),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "LOGIN_SETLANG_SELECT_TITLE".tr(),
                            style: TextStyle(fontSize: 24 / textScale),
                          ),
                        ),
                      ),
                      Container(
                        // 選擇原始語言
                        alignment: Alignment.topLeft,
                        margin: EdgeInsets.only(
                            top: contextHeight * 0.015,
                            left: leftRightMargin,
                            right: leftRightMargin),
                        height: contextHeight * 0.04,
                        child: Text(
                          "LOGIN_SETLANG_ORIG_LANG_TXT".tr(),
                          style: TextStyle(fontSize: 18 / textScale),
                        ),
                      ),
                      Container(
                          margin: EdgeInsets.only(
                              left: leftRightMargin, right: leftRightMargin),
                          height: contextWidth * 0.15,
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
                        height: contextHeight * 0.04,
                        child: Text(
                          "LOGIN_SETLANG_TARG_LANG_TXT".tr(),
                          style: TextStyle(fontSize: 18 / textScale),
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
                            top: contextHeight * 0.08,
                            left: leftRightMargin * 2,
                            right: leftRightMargin * 2),
                        height: contextHeight * 0.065,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red),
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
                              style: TextStyle(
                                  fontSize: 20 / textScale,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(top: contextHeight * 0.01),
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
                                fontSize: 15 / textScale),
                          ),
                        ),
                      )
                    ],
                  ),
                )),
          ],
        ),
      ),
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
