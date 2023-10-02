import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
// firebase

import 'set_language_page.dart';
import 'sign_up_page.dart';
import '../control_page_and_auth.dart';

class LoggingPage extends StatefulWidget {
  const LoggingPage({super.key});

  @override
  State<LoggingPage> createState() => _LoggingPageState();
}

class _LoggingPageState extends State<LoggingPage> {
  final double loggingBottomHeight = 551.0.h;
  final double leftRightMargin = 30.0.w;
  final double loggingTextFieldHeight = 95.0.h;
  final emailAddrController = TextEditingController();
  final passwdController = TextEditingController();

  late bool _passwdIsVisible;
  late bool _passwdIsChanged;
  late bool _passwdIsViable;
  late bool _passwdIsTooShort;
  Color loggingTextColor = Colors.red;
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
                            top: 46.0.h,
                            left: leftRightMargin,
                            right: leftRightMargin),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "LOGIN_LOGIN_TXT".tr(),
                            style: TextStyle(fontSize: 24.sp),
                          ),
                        ),
                      ),
                      Container(
                        // 輸入帳號
                        margin: EdgeInsets.only(
                            top: 40.0.h,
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
                              controller: emailAddrController,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        // 輸入密碼
                        margin: EdgeInsets.only(
                            top: 13.0.h,
                            left: leftRightMargin,
                            right: leftRightMargin),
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
                            // 這邊去偵測輸入的 email 是否正確
                            Container(
                              // 密碼是否正確
                              alignment: Alignment.centerLeft,

                              height: 18.0.h,
                              child: Text(
                                !_passwdIsChanged
                                    ? ""
                                    : _passwdIsTooShort
                                        ? "LOGIN_INVALID_PASSWD_NOTICE".tr()
                                        : !_passwdIsViable
                                            ? "LOGIN_PASSWDORD_NOT_VIABLE".tr()
                                            : "",
                                style: TextStyle(
                                    color: Colors.red, fontSize: 12.sp),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        // 登入按鈕
                        margin: EdgeInsets.only(
                            top: 90.0.h,
                            left: leftRightMargin,
                            right: leftRightMargin),
                        height: 56.0.h,
                        child: FilledButton(
                          onPressed: signInWithEmailAndPassword,
                          child: Align(
                            alignment: Alignment.center,
                            child: Text(
                              "LOGIN_LOGIN_BTN".tr(),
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
                            Text("LOGIN_SIGNUP_REC_TXT".tr(),
                                style: TextStyle(fontSize: 14.sp)),
                            Container(
                              margin: EdgeInsets.only(left: 10.w),
                              child: GestureDetector(
                                  onTapDown: (details) {
                                    setState(() {
                                      loggingTextColor = Colors.blue;
                                    });
                                  },
                                  onTapUp: (details) {
                                    setState(() {
                                      loggingTextColor = Colors.red;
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
                                                  const SignUpPage()));
                                    }
                                  },
                                  child: Text("LOGIN_SIGNUP_REC_BTN".tr(),
                                      style: TextStyle(
                                          fontSize: 15.sp,
                                          color: loggingTextColor,
                                          decoration:
                                              TextDecoration.underline))),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
      bottomNavigationBar: const BottomAppBar(),
    );
  }

  Future<void> signInWithEmailAndPassword() async {
    final navigator = Navigator.of(context);
    try {
      await Auth().signInWithEmailAndPassword(
          email: emailAddrController.text.trim(),
          password: passwdController.text.trim());
    } on FirebaseAuthException catch (_) {
      _passwdIsViable = false;
      refresh();
    }
    // 設定語言頁面，因為使用 push method，所以在 set_language_page 要使用 pop method
    // 會寫在這邊的理由為，等登入了之後要自動跳轉
    navigator
        .push(MaterialPageRoute(builder: (context) => const SetLanguagePage()));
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
