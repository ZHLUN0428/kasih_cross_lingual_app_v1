import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';

import 'logging_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final double loggingBottomHeight = 551.0.h;
  final double leftRightMargin = 30.0.w;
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
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        // 觸摸收起鍵盤
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: Scaffold(
        // resizeToAvoidBottomInset: false,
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
            SizedBox(height: 225.0.h, child: const Placeholder()),
            // 2. 放置
            SizedBox(
              height: loggingBottomHeight,
              child: Container(
                margin: EdgeInsets.only(
                    left: leftRightMargin, right: leftRightMargin),
                child: Column(
                  children: [
                    Container(
                      // 放登入提醒
                      margin: EdgeInsets.only(top: 46.0.h),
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
                      margin: EdgeInsets.only(top: 40.0.h),
                      height: 83.0.h,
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
                                if (signupEmailAddrController.text.isEmpty) {
                                  return;
                                }
                                if (regex
                                    .hasMatch(signupEmailAddrController.text)) {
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
                      alignment: Alignment.centerLeft,
                      height: 19.0.h,
                      child: Text(
                        _isValidEmailAddr
                            ? ""
                            : "LOGIN_INVALID_EMAIL_NOTICE".tr(),
                        style: TextStyle(color: Colors.red, fontSize: 12.sp),
                      ),
                    ),
                    SizedBox(
                      // 輸入密碼

                      height: 83.0.h,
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
                                if (signupPasswdController.text.isEmpty) return;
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
                        ],
                      ),
                    ),
                    Container(
                        // margin: EdgeInsets.only(top: .0.h),
                        alignment: Alignment.centerLeft,
                        height: 19.0.h,
                        child: Text(
                          _passwdIsOK ? "" : "LOGIN_INVALID_PASSWD_NOTICE".tr(),
                          style: TextStyle(color: Colors.red, fontSize: 12.sp),
                        )),
                    SizedBox(
                      // 驗證密碼
                      height: 83.0.h,
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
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
                        // margin: EdgeInsets.only(top: .0.h),
                        alignment: Alignment.centerLeft,
                        height: 19.0.h,
                        child: Text(
                          _passwdIsValidated
                              ? ""
                              : "LOGIN_INVALID_CONFIRMED_PASSWD_NOTICE".tr(),
                          style: const TextStyle(color: Colors.red),
                        )),
                    Container(
                      // 註冊／建立帳號
                      margin: EdgeInsets.only(top: 26.0.h),
                      height: 56.0.h,
                      child: FilledButton(
                        onPressed: () {
                          // 登入系統坐在這邊，他會 post 到後端比對是否有這個帳號
                        },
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
                          GestureDetector(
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
                              child: Text("LOGIN_LOGIN_TXT".tr(),
                                  style: TextStyle(
                                      fontSize: 15.sp,
                                      color: signupTextColor,
                                      decoration: TextDecoration.underline))),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          ]),
        ),
        // 為了讓底下有操作空間，這邊必須要用一個空的 appbar
        bottomNavigationBar: const BottomAppBar(),
      ),
    );
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is disposed.
    signupPasswdController.dispose();
    signupEmailAddrController.dispose();
    signupConfirmPasswdController.dispose();
    super.dispose();
  }
}
