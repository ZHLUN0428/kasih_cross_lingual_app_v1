import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/loggingPage/sign_in_page.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../controls/control_page_and_auth.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final signupEmailAddrController = TextEditingController();
  final signupPasswdController = TextEditingController();
  final signupConfirmPasswdController = TextEditingController();
  Color signupTextColor = Colors.red;
  final String backgroundPosition = "assets/backgrounds/";
  bool canSignUp = true;

  // 密碼
  // late bool _passwdIsVisible;
  late bool _passwdIsOK;
  late bool _passwdIsValidated;
  late bool _isValidEmailAddr;
  late bool _isPasswdTouched;
  late bool _isPasswdConfirmTouched;
  bool _isValidPhoneNumber(String input) {
    RegExp phoneRegex = RegExp(r'(?:0|886-?)9\d{2}-?\d{6}');
    return phoneRegex.hasMatch(input);
  }

  String emailErrorMessage = '';

  @override
  void initState() {
    super.initState();

    _passwdIsOK = true;
    _passwdIsValidated = true;
    _isValidEmailAddr = true;
    _isPasswdTouched = false;
    _isPasswdConfirmTouched = false;
  }

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    final double leftRightMargin = contextWidth * 0.07;
    double loggingTextFieldHeight = 0;
    if (contextHeight < 700) {
      loggingTextFieldHeight = contextHeight * 0.11;
    } else if (contextHeight < 750) {
      loggingTextFieldHeight = contextHeight * 0.105;
    } else {
      loggingTextFieldHeight = contextHeight * 0.1;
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
                              top: contextHeight * 0.02,
                              left: leftRightMargin,
                              right: leftRightMargin),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "LOGIN_SIGNUP_TITLE".tr(),
                              style: TextStyle(fontSize: 24 / textScale),
                            ),
                          ),
                        ),
                        Container(
                          // 輸入帳號
                          margin: EdgeInsets.only(
                              top: contextHeight * 0.015,
                              left: leftRightMargin,
                              right: leftRightMargin),
                          height: loggingTextFieldHeight,
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "LOGIN_EMAIL_TXT".tr(),
                                  style: TextStyle(fontSize: 18 / textScale),
                                ),
                              ),
                              TextField(
                                decoration: const InputDecoration(
                                  prefixIcon:
                                      Icon(Icons.account_circle_rounded),
                                ),
                                cursorColor: Colors.red,
                                controller: signupEmailAddrController,
                                onChanged: (_) {
                                  RegExp regex = RegExp(
                                      "^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+.[a-zA-Z]{2,}\$");
                                  RegExp phoneRegex =
                                      RegExp(r'(?:0|886-?)9\d{2}-?\d{6}');
                                  setState(() {
                                    emailErrorMessage = "";
                                    if (signupEmailAddrController
                                        .text.isEmpty) {
                                      return;
                                    }
                                    if (regex.hasMatch(
                                        signupEmailAddrController.text)) {
                                      _isValidEmailAddr = true;
                                    }
                                    if (phoneRegex.hasMatch(
                                        signupEmailAddrController.text)) {
                                      _isValidEmailAddr = true;
                                    } else {
                                      _isValidEmailAddr = false;
                                    }
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        Container(
                          // 密碼是否正確
                          alignment: Alignment.topLeft,
                          margin: EdgeInsets.only(
                              left: leftRightMargin, right: leftRightMargin),
                          height: contextHeight * 0.02,
                          child: Text(
                            _isValidEmailAddr
                                ? emailErrorMessage
                                : "LOGIN_INVALID_EMAIL_NOTICE".tr(),
                            style: TextStyle(
                                color: Colors.red, fontSize: 12 / textScale),
                          ),
                        ),
                        Container(
                          // 輸入密碼
                          margin: EdgeInsets.only(
                              left: leftRightMargin, right: leftRightMargin),
                          height: loggingTextFieldHeight,
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "LOGIN_PASSWORD_TXT".tr(),
                                  style: TextStyle(fontSize: 18 / textScale),
                                ),
                              ),
                              TextField(
                                obscureText: false,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.key),
                                  suffixIcon: _isPasswdTouched
                                      ? _passwdIsOK
                                          ? const Icon(
                                              Icons.check_circle_outline,
                                              color: Colors.green,
                                            )
                                          : Icon(
                                              Icons.error_outline_outlined,
                                              color: Colors.red[100],
                                            )
                                      : null,
                                ),
                                cursorColor: Colors.red,
                                controller: signupPasswdController,
                                onChanged: (_) {
                                  // print(signupPasswdController.text);
                                  // 比對 passwd 是否為正確
                                  RegExp regex = RegExp('^(?!.*[%~]).{6,}\$');
                                  setState(() {
                                    _isPasswdTouched = true;
                                    if (signupPasswdController.text.isEmpty) {
                                      return;
                                    }
                                    if (!regex.hasMatch(
                                        signupPasswdController.text)) {
                                      _passwdIsOK = false;
                                    } else {
                                      _passwdIsOK = true;
                                    }
                                  });
                                },
                              ),
                              // 這邊去偵測輸入的 email 是否正確
                            ],
                          ),
                        ),
                        Container(
                            // margin: EdgeInsets.only(top: .0.h),
                            alignment: Alignment.topLeft,
                            margin: EdgeInsets.only(
                                left: leftRightMargin, right: leftRightMargin),
                            height: contextHeight * 0.02,
                            child: Text(
                              _passwdIsOK
                                  ? ""
                                  : "LOGIN_INVALID_PASSWD_NOTICE".tr(),
                              style: TextStyle(
                                  color: Colors.red, fontSize: 12 / textScale),
                            )),
                        Container(
                          margin: EdgeInsets.only(
                              left: leftRightMargin, right: leftRightMargin),
                          // 驗證密碼
                          height: loggingTextFieldHeight,
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.topLeft,
                                child: Text(
                                  "LOGIN_PASSWORD_CONFIRM_TXT".tr(),
                                  style: TextStyle(fontSize: 18 / textScale),
                                ),
                              ),
                              TextField(
                                obscureText: false,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.verified),
                                  suffixIcon: _isPasswdConfirmTouched
                                      ? _passwdIsValidated
                                          ? const Icon(
                                              Icons.check_circle_outline,
                                              color: Colors.green,
                                            )
                                          : Icon(
                                              Icons.error_outline_outlined,
                                              color: Colors.red[100],
                                            )
                                      : null,
                                ),
                                cursorColor: Colors.red,
                                controller: signupConfirmPasswdController,
                                onChanged: (_) {
                                  // 確認是否跟密碼完全相同
                                  setState(() {
                                    _isPasswdConfirmTouched = true;
                                    if (!_passwdIsOK) {
                                      _passwdIsValidated = false;
                                    }
                                    if (signupPasswdController.text ==
                                        signupConfirmPasswdController.text) {
                                      _passwdIsValidated = true;
                                    } else {
                                      _passwdIsValidated = false;
                                    }
                                  });
                                },
                              ),
                              // 這邊去偵測輸入的 email 是否正確
                            ],
                          ),
                        ),
                        Container(
                            alignment: Alignment.topLeft,
                            margin: EdgeInsets.only(
                                left: leftRightMargin, right: leftRightMargin),
                            height: contextHeight * 0.02,
                            child: Text(
                              _passwdIsValidated
                                  ? ""
                                  : "LOGIN_INVALID_CONFIRMED_PASSWD_NOTICE"
                                      .tr(),
                              style: TextStyle(
                                  color: Colors.red, fontSize: 12 / textScale),
                            )),
                        Container(
                          // 註冊／建立帳號
                          margin: EdgeInsets.only(
                              top: contextHeight * 0.005,
                              left: leftRightMargin * 2,
                              right: leftRightMargin * 2),
                          height: contextHeight * 0.065,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red),
                            onPressed: canSignUp
                                ? createUserWithEmailAndPassword
                                : null,
                            child: Align(
                              alignment: Alignment.center,
                              child: Text(
                                "LOGIN_SIGNUP_REC_BTN".tr(),
                                style: TextStyle(
                                    fontSize: 20 / textScale,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: contextHeight * 0.04,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("LOGIN_BACK_TO_LOGIN_TXT".tr(),
                                  style: TextStyle(fontSize: 14 / textScale)),
                              Container(
                                margin: const EdgeInsets.only(left: 5),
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
                                                  const LoggingPage()));
                                    }
                                  },
                                  child: Text("LOGIN_LOGIN_BTN".tr(),
                                      style: TextStyle(
                                          fontSize: 15 / textScale,
                                          color: signupTextColor,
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

  Future<void> createUserWithEmailAndPassword() async {
    final navigator = Navigator.of(context);
    setState(() {
      canSignUp = false;
    });

    if (_isValidEmailAddr && _passwdIsValidated && _passwdIsOK) {
      try {
        String emailToRegister = signupEmailAddrController.text.trim();

        // 如果是电话号码，加上"@gmail.com"
        // 還敢用 chatGPT 啊，簡體都露餡了
        if (_isValidPhoneNumber(emailToRegister)) {
          emailToRegister += "@gmail.com";
        }
        await Auth().createUserWithEmailAndPassword(
          email: emailToRegister,
          password: signupPasswdController.text.trim(),
        );
        signInWithEmailAndPassword();
        setState(() {
          canSignUp = true;
        });
        navigator.pop();
      } on FirebaseAuthException catch (e) {
        if (e.code == "email-already-in-use") {
          setState(() {
            emailErrorMessage = "LOGIN_EMAIL_ALREADY_IN_USE".tr();
            canSignUp = true;
          });
        }
        return;
      }
    }
    // 設定語言頁面，因為使用 push method，所以在 set_language_page 要使用 pop method
    // 會寫在這邊的理由為，等登入了之後要自動跳轉
    // navigator
    //     .push(MaterialPageRoute(builder: (context) => const SetLanguagePage()));
    setState(() {
      canSignUp = true;
    });
  }

  Future<void> signInWithEmailAndPassword() async {
    try {
      await Auth().signInWithEmailAndPassword(
          email: signupEmailAddrController.text.trim(),
          password: signupPasswdController.text.trim());
    } on FirebaseAuthException catch (_) {}
  }
}
