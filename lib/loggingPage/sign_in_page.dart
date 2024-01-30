import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
// firebase

import 'sign_up_page.dart';
import 'validate_functions.dart';
import '../controls/control_page_and_auth.dart';

class LoggingPage extends StatefulWidget {
  const LoggingPage({super.key});

  @override
  State<LoggingPage> createState() => _LoggingPageState();
}

class _LoggingPageState extends State<LoggingPage> {
  final emailAddrController = TextEditingController();
  final passwdController = TextEditingController();
  final String backgroundPosition = "assets/backgrounds/";
  bool canLogin = true;
  late bool _passwdIsVisible;
  late bool _passwdIsChanged;
  late bool _passwdIsViable;
  late bool _passwdIsTooShort;
  Color loggingTextColor = Colors.red;

  bool _isValidPhoneNumber(String input) {
    RegExp phoneRegex = RegExp(r'(?:0|886-?)9\d{2}-?\d{6}');
    return phoneRegex.hasMatch(input);
  }

  @override
  void initState() {
    super.initState();
    _passwdIsVisible = true;

    _passwdIsTooShort = true;
    _passwdIsChanged = false;
    _passwdIsViable = false;
  }

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    final double leftRightMargin = contextWidth * 0.07;
    double loggingTextFieldHeight = 0;
    if (contextHeight < 700) {
      loggingTextFieldHeight = contextHeight * 0.13;
    } else if (contextHeight < 750) {
      loggingTextFieldHeight = contextHeight * 0.12;
    } else {
      loggingTextFieldHeight = contextHeight * 0.13;
    }

    return Scaffold(
      // 找不到更好的寫法了
      resizeToAvoidBottomInset: true,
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
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          // 放登入提醒
                          margin: EdgeInsets.only(
                              top: contextHeight * 0.03,
                              left: leftRightMargin,
                              right: leftRightMargin),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "LOGIN_LOGIN_TXT".tr(),
                              style: TextStyle(fontSize: 24 / textScale),
                            ),
                          ),
                        ),
                        Container(
                          // 輸入帳號
                          margin: EdgeInsets.only(
                              top: contextHeight * 0.04,
                              left: leftRightMargin,
                              right: leftRightMargin),
                          height: loggingTextFieldHeight,
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "LOGIN_EMAIL_TXT".tr(),
                                  style: TextStyle(fontSize: 16 / textScale),
                                ),
                              ),
                              Form(
                                autovalidateMode: AutovalidateMode.always,
                                child: TextFormField(
                                  validator: validateEmail,
                                  decoration: const InputDecoration(
                                    prefixIcon:
                                        Icon(Icons.account_circle_rounded),
                                  ),
                                  cursorColor: Colors.red,
                                  controller: emailAddrController,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          // 輸入密碼
                          margin: EdgeInsets.only(
                              top: contextHeight * 0.01,
                              left: leftRightMargin,
                              right: leftRightMargin),
                          height: loggingTextFieldHeight,
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "LOGIN_PASSWORD_TXT".tr(),
                                  style: TextStyle(fontSize: 16 / textScale),
                                ),
                              ),
                              Form(
                                autovalidateMode: AutovalidateMode.always,
                                child: TextFormField(
                                  validator: validatePasswd,
                                  onChanged: (_) {
                                    setState(() {
                                      _passwdIsChanged = true;
                                      _passwdIsViable = true;
                                      if (passwdController.text.length < 6) {
                                        _passwdIsTooShort = true;
                                      } else {
                                        _passwdIsTooShort = false;
                                      }
                                    });
                                  },
                                  obscureText: _passwdIsVisible,
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(Icons.key),
                                    suffixIcon: IconButton(
                                      icon: Icon(!_passwdIsVisible
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined),
                                      onPressed: () {
                                        // 傳換 password 是否可以被看到
                                        setState(() {
                                          _passwdIsVisible = !_passwdIsVisible;
                                        });
                                      },
                                    ),
                                  ),
                                  cursorColor: Colors.red,
                                  controller: passwdController,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          // 登入按鈕
                          margin: EdgeInsets.only(
                              top: contextHeight * 0.05,
                              left: leftRightMargin * 2,
                              right: leftRightMargin * 2),
                          height: contextHeight * 0.065,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red),
                            onPressed:
                                canLogin ? signInWithEmailAndPassword : null,
                            child: Container(
                              alignment: Alignment.center,
                              child: Text(
                                "LOGIN_LOGIN_BTN".tr(),
                                style: TextStyle(
                                    fontSize: 20 / textScale,
                                    color:
                                        const Color.fromARGB(255, 26, 25, 25)),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: contextHeight * 0.04,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("LOGIN_SIGNUP_REC_TXT".tr(),
                                  style: TextStyle(fontSize: 14 / textScale)),
                              Container(
                                margin: const EdgeInsets.only(left: 10),
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                      padding: const EdgeInsets.all(0)),
                                  onPressed: () {
                                    if (Navigator.canPop(context)) {
                                      Navigator.pop(context);
                                    } else {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  const SignUpPage()));
                                    }
                                  },
                                  child: Text("LOGIN_SIGNUP_REC_BTN".tr(),
                                      style: TextStyle(
                                          fontSize: 15 / textScale,
                                          color: loggingTextColor,
                                          decoration:
                                              TextDecoration.underline)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  String? validatePasswd(String? value) {
    return !_passwdIsChanged
        ? ""
        : _passwdIsTooShort
            ? "LOGIN_INVALID_PASSWD_NOTICE".tr()
            : !_passwdIsViable
                ? "LOGIN_PASSWDORD_NOT_VIABLE".tr()
                : "";
  }

  Future<void> signInWithEmailAndPassword() async {
    // final navigator = Navigator.of(context);
    canLogin = false;
    refresh();
    try {
      String emailToLogin = emailAddrController.text.trim();

      // 如果是电话号码，加上"@gmail.com"
      if (_isValidPhoneNumber(emailToLogin)) {
        emailToLogin += "@gmail.com";
      }
      await Auth().signInWithEmailAndPassword(
          email: emailToLogin, password: passwdController.text.trim());
    } on FirebaseAuthException catch (_) {
      _passwdIsViable = false;
      canLogin = true;
      refresh();
      return;
    }
    // 設定語言頁面，因為使用 push method，所以在 set_language_page 要使用 pop method
    // 會寫在這邊的理由為，等登入了之後要自動跳轉
    // navigator
    // .push(MaterialPageRoute(builder: (context) => const SetLanguagePage()));
    canLogin = true;
  }

  refresh() {
    setState(() {});
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is disposed.
    passwdController.dispose();
    emailAddrController.dispose();
    super.dispose();
  }
}
