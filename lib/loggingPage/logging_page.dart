import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';

class LoggingPage extends StatefulWidget {
  const LoggingPage({super.key});

  @override
  State<LoggingPage> createState() => _LoggingPageState();
}

class _LoggingPageState extends State<LoggingPage> {
  final double loggingBottomHeight = 551.0.h;
  final double leftRightMargin = 30.0.w;
  final emailAddrController = TextEditingController();
  final passwdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // TODO 把偵測是否正確的放上去
    emailAddrController.addListener(() {});
    passwdController.addListener(() {});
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
            SizedBox(height: 225.0.h, child: Placeholder()),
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
                            cursorColor: Colors.red,
                            controller: emailAddrController,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      // 輸入密碼
                      margin: EdgeInsets.only(top: 13.0.h),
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
                            cursorColor: Colors.red,
                            controller: passwdController,
                          ),
                          // 這邊去偵測輸入的 email 是否正確
                        ],
                      ),
                    ),
                    Container(
                      // 登入按鈕
                      margin: EdgeInsets.only(top: 115.0.h),
                      height: 56.0.h,
                      child: FilledButton(
                        onPressed: () {
                          // 登入系統坐在這邊，他會 post 到後端比對是否有這個帳號
                        },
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
                          GestureDetector(
                              onTap: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        // TODO 註冊帳號葉面
                                        builder: (context) => Placeholder()));
                              },
                              child: Text("LOGIN_SIGNUP_REC_BTN".tr(),
                                  style: TextStyle(
                                      fontSize: 15.sp,
                                      color: Colors.red,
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
    passwdController.dispose();
    emailAddrController.dispose();
    super.dispose();
  }
}
