import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/loggingPage/sign_in_page.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'set_language_page.dart';
import '../control_page_and_auth.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final double loggingBottomHeight = 551.0.h;
  final double leftRightMargin = 30.0.w;
  final double loggingTextFieldHeight = 95.0.h;
  final signupEmailAddrController = TextEditingController();
  final signupPasswdController = TextEditingController();
  final signupConfirmPasswdController = TextEditingController();
  Color signupTextColor = Colors.red;

  // 密碼
  // late bool _passwdIsVisible;
  late bool _passwdIsOK;
  late bool _passwdIsValidated;
  late bool _isValidEmailAddr;
  late bool _isPasswdTouched;
  late bool _isPasswdConfirmTouched;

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
                            top: 30.0.h,
                            left: leftRightMargin,
                            right: leftRightMargin),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "LOGIN_SIGNUP_TITLE".tr(),
                            style: TextStyle(fontSize: 24.sp),
                          ),
                        ),
                      ),
                      Container(
                        // 輸入帳號
                        margin: EdgeInsets.only(
                            top: 15.0.h,
                            left: leftRightMargin,
                            right: leftRightMargin),
                        height: loggingTextFieldHeight,
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "LOGIN_EMAIL_TXT".tr(),
                                style: TextStyle(fontSize: 18.sp),
                              ),
                            ),
                            TextField(
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.mail),
                              ),
                              cursorColor: Colors.red,
                              controller: signupEmailAddrController,
                              onChanged: (_) {
                                RegExp regex = RegExp(
                                    "^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+.[a-zA-Z]{2,}\$");
                                setState(() {
                                  emailErrorMessage = "";
                                  if (signupEmailAddrController.text.isEmpty) {
                                    return;
                                  }
                                  if (regex.hasMatch(
                                      signupEmailAddrController.text)) {
                                    _isValidEmailAddr = true;
                                  } else {
                                    _isValidEmailAddr = false;
                                  }
                                });
                              },
                            ),
                            Container(
                              // 密碼是否正確
                              alignment: Alignment.topLeft,
                              margin: EdgeInsets.only(
                                  left: leftRightMargin,
                                  right: leftRightMargin),
                              height: 18.0.h,
                              child: Text(
                                _isValidEmailAddr
                                    ? emailErrorMessage
                                    : "LOGIN_INVALID_EMAIL_NOTICE".tr(),
                                style: TextStyle(
                                    color: Colors.red, fontSize: 12.sp),
                              ),
                            ),
                          ],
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
                                style: TextStyle(fontSize: 18.sp),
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
                                  if (!regex
                                      .hasMatch(signupPasswdController.text)) {
                                    _passwdIsOK = false;
                                  } else {
                                    _passwdIsOK = true;
                                  }
                                });
                              },
                            ),
                            // 這邊去偵測輸入的 email 是否正確
                            Container(
                                // margin: EdgeInsets.only(top: .0.h),
                                alignment: Alignment.topLeft,
                                margin: EdgeInsets.only(
                                    left: leftRightMargin,
                                    right: leftRightMargin),
                                height: 19.0.h,
                                child: Text(
                                  _passwdIsOK
                                      ? ""
                                      : "LOGIN_INVALID_PASSWD_NOTICE".tr(),
                                  style: TextStyle(
                                      color: Colors.red, fontSize: 12.sp),
                                )),
                          ],
                        ),
                      ),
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
                                style: TextStyle(fontSize: 18.sp),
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
                        // 註冊／建立帳號
                        margin: EdgeInsets.only(
                            top: 26.0.h,
                            left: leftRightMargin,
                            right: leftRightMargin),
                        height: 56.0.h,
                        child: FilledButton(
                          onPressed: createUserWithEmailAndPassword,
                          child: Align(
                            alignment: Alignment.center,
                            child: Text(
                              "LOGIN_SIGNUP_REC_BTN".tr(),
                              style: TextStyle(fontSize: 20.sp),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(top: 6.0.h),
                        height: 28.0.h,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("LOGIN_BACK_TO_LOGIN_TXT".tr(),
                                style: TextStyle(fontSize: 14.sp)),
                            Container(
                              margin: EdgeInsets.only(left: 10.w),
                              child: GestureDetector(
                                  onTapDown: (details) {
                                    setState(() {
                                      signupTextColor = Colors.blue;
                                    });
                                  },
                                  onTapUp: (details) {
                                    setState(() {
                                      signupTextColor = Colors.red;
                                    });
                                  },
                                  onTap: () {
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
                                          fontSize: 15.sp,
                                          color: signupTextColor,
                                          decoration:
                                              TextDecoration.underline))),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        // 存在的目的只是要把下面填滿
                        // 不知道為啥要填滿，非常詭異
                        height: 100,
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

  Future<void> createUserWithEmailAndPassword() async {
    final navigator = Navigator.of(context);
    if (_isValidEmailAddr && _passwdIsValidated && _passwdIsOK) {
      try {
        await Auth().createUserWithEmailAndPassword(
          email: signupEmailAddrController.text.trim(),
          password: signupPasswdController.text.trim(),
        );
        signInWithEmailAndPassword();
        navigator.pop();
      } on FirebaseAuthException catch (e) {
        if (e.code == "email-already-in-use") {
          setState(() {
            emailErrorMessage = "LOGIN_EMAIL_ALREADY_IN_USE".tr();
          });
        }
      }
    }
    // 設定語言頁面，因為使用 push method，所以在 set_language_page 要使用 pop method
    // 會寫在這邊的理由為，等登入了之後要自動跳轉
    navigator
        .push(MaterialPageRoute(builder: (context) => const SetLanguagePage()));
  }

  Future<void> signInWithEmailAndPassword() async {
    try {
      await Auth().signInWithEmailAndPassword(
          email: signupEmailAddrController.text.trim(),
          password: signupPasswdController.text.trim());
    } on FirebaseAuthException catch (_) {}
  }
}
