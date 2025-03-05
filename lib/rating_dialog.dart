import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:easy_localization/easy_localization.dart';

class RatingDialog {
  // 檢查是否有需要顯示的問卷，並根據時間戳顯示對話框
  
  static Future<void> checkAndShowSurvey(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final lastShownList = prefs.getStringList('answeredSurveys') ?? [];
    final currentTime = DateTime.now().millisecondsSinceEpoch;
    const appearTimeInMillis = 24 * 60 * 60 * 1000; // 設定時間間隔（此處設定為3小時顯示）
    
    
    // 從 Firebase Firestore 中讀取所有的問卷集合
    QuerySnapshot surveySnapshot =
        await FirebaseFirestore.instance.collection('surveys').get();

    // 遍歷每個問卷文件，檢查是否可見以及是否符合顯示條件
    for (var surveyDoc in surveySnapshot.docs) {
      if (surveyDoc.exists && surveyDoc['isVisible'] == true) {
        String surveyId = surveyDoc.id;
        int lastShown = int.tryParse(lastShownList
                .firstWhere((e) => e.startsWith(surveyId),
                    orElse: () => '$surveyId:0')
                .split(':')[1]) ??
            0;

        // 如果距離上次顯示的時間已經超過定義的間隔時間，則顯示問卷
        if (currentTime - lastShown >= appearTimeInMillis) {
          // 使用根 navigator 的 context 並確保 context 仍然有效
          if (context.mounted) {
            await showRatingDialog(context, surveyId);
          }

          // 更新問卷的顯示時間戳
          lastShownList.removeWhere((e) => e.startsWith(surveyId));
          lastShownList.add('$surveyId:$currentTime');
          await prefs.setStringList('answeredSurveys', lastShownList);
        }
      }
    }
  }

  // 顯示問卷的對話框，並處理評分提交的邏輯
  static Future<void> showRatingDialog(
      BuildContext context, String surveyId) async {
    if (!context.mounted) return; // 確保 context 仍然掛載在 widget 樹中

    final mediaQuery = MediaQuery.of(context);
    final dialogWidth = mediaQuery.size.width * 0.8;
    final dialogHeight = mediaQuery.size.height * 0.6;

    // 在對話框顯示之前獲取 ScaffoldMessengerState
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    // 獲取使用者選擇的語言代碼
    final String currentLanguage = context.locale.languageCode;
    
    // 從 Firebase Firestore 中讀取指定問卷下的所有問題
    QuerySnapshot questionSnapshot = await FirebaseFirestore.instance
        .collection('surveys')
        .doc(surveyId)
        .collection('questions')
        .get();

    // 遍歷每個問題文件，檢查是否可見
    for (var questionDoc in questionSnapshot.docs) {
      if (questionDoc.exists && questionDoc['isVisible'] == true) {
        String questionId = questionDoc.id;

        // 動態選擇使用者語言的 title 和 description
        String surveyTitle =
            questionDoc['title'][currentLanguage] ?? questionDoc['title']['en'];
        String questionText = questionDoc['description'][currentLanguage] ??
            questionDoc['description']['en'];

        if (context.mounted) {
          showDialog(
            context: context,
            builder: (BuildContext dialogContext) {
              double rating = 0.0;
              bool isSubmitting = false; // 防止多次點擊的標誌位

              return StatefulBuilder(
                builder: (context, setState) {
                  return Dialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Container(
                      width: dialogWidth,
                      height: dialogHeight,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            surveyTitle,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent,
                            ),
                          ),
                          const SizedBox(height: 20),
                          // 這裡包裹 SingleChildScrollView，只讓 questionText 可以滑動
                          Expanded(
                            child: SingleChildScrollView(
                              child: Text(
                                questionText,
                                style: const TextStyle(fontSize: 18),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          RatingBar.builder(
                            initialRating: 0,
                            minRating: 1,
                            direction: Axis.horizontal,
                            allowHalfRating: false,
                            itemCount: 5,
                            itemPadding:
                                const EdgeInsets.symmetric(horizontal: 4.0),
                            itemBuilder: (context, _) => const Icon(
                              Icons.star,
                              color: Colors.redAccent,
                            ),
                            onRatingUpdate: (newRating) {
                              rating = newRating;
                            },
                          ),
                          const SizedBox(height: 20),
                          Text(
                            "HOME_RATE_STARS_TXT".tr(),
                            style: const TextStyle(
                                fontSize: 16, color: Colors.grey),
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Expanded(
                                child: TextButton(
                                  onPressed: () {
                                    Navigator.of(dialogContext).pop();
                                  },
                                  child: Text(
                                    "HOME_RATE_CANCEL_TXT".tr(),
                                    style: const TextStyle(
                                        fontSize: 16, color: Colors.redAccent),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: isSubmitting
                                      ? null
                                      : () async {
                                          setState(() {
                                            isSubmitting = true;
                                          });

                                          Navigator.of(dialogContext).pop();

                                          // 檢查是否有使用者登入
                                          String? userId = FirebaseAuth
                                              .instance.currentUser?.uid;

                                          // 生成唯一的評分ID
                                          String ratingId = FirebaseFirestore
                                              .instance
                                              .collection('surveys')
                                              .doc()
                                              .id;

                                          Map<String, dynamic> ratingData = {
                                            'userId': userId,
                                            'ratingValue': rating,
                                            'timestamp':
                                                FieldValue.serverTimestamp(),
                                          };

                                          try {
                                            // 檢查是否已經存在此 ratingId 的評分記錄
                                            DocumentSnapshot existingRating =
                                                await FirebaseFirestore.instance
                                                    .collection('surveys')
                                                    .doc(surveyId)
                                                    .collection('questions')
                                                    .doc(questionId)
                                                    .collection('ratings')
                                                    .doc(ratingId)
                                                    .get();

                                            if (!existingRating.exists) {
                                              // 如果記錄不存在，則上傳評分數據
                                              await FirebaseFirestore.instance
                                                  .collection('surveys')
                                                  .doc(surveyId)
                                                  .collection('questions')
                                                  .doc(questionId)
                                                  .collection('ratings')
                                                  .doc(ratingId)
                                                  .set(ratingData);

                                              // 標記問卷為已回應
                                              await _markSurveyAsAnswered(
                                                  surveyId);

                                              // 顯示成功的 SnackBar
                                              scaffoldMessenger.showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'HOME_RATE_SUCCESS'.tr(),
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                  behavior:
                                                      SnackBarBehavior.floating,
                                                  backgroundColor:
                                                      Colors.redAccent,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  margin: const EdgeInsets.only(
                                                    bottom: 20,
                                                    right: 20,
                                                    left: 20,
                                                  ),
                                                  elevation: 6.0,
                                                  duration: const Duration(
                                                      seconds: 1),
                                                ),
                                              );
                                            } else {
                                              // 如果記錄已存在，則顯示提示信息
                                              scaffoldMessenger.showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'HOME_RATE_ALREADY_SEND'
                                                        .tr(),
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                  behavior:
                                                      SnackBarBehavior.floating,
                                                  backgroundColor:
                                                      Colors.orangeAccent,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  margin: const EdgeInsets.only(
                                                    bottom: 20,
                                                    right: 20,
                                                    left: 20,
                                                  ),
                                                  elevation: 6.0,
                                                  duration: const Duration(
                                                      seconds: 1),
                                                ),
                                              );
                                            }
                                          } catch (e) {
                                            // 提交失敗的處理邏輯
                                            scaffoldMessenger.showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  '${'HOME_RATE_FAILED'.tr()}：$e',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                behavior:
                                                    SnackBarBehavior.floating,
                                                backgroundColor:
                                                    Colors.redAccent,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                margin: const EdgeInsets.only(
                                                  bottom: 20,
                                                  right: 20,
                                                  left: 20,
                                                ),
                                                elevation: 6.0,
                                                duration:
                                                    const Duration(seconds: 2),
                                              ),
                                            );
                                          } finally {
                                            if (context.mounted) {
                                              setState(() {
                                                isSubmitting = false;
                                              });
                                            }
                                          }
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    "HOME_RATE_CONFIRM_TXT".tr(),
                                    style: const TextStyle(
                                        fontSize: 16, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        }
      }
    }
  }

  // 標記問卷為已回應，並更新時間戳
  static Future<void> _markSurveyAsAnswered(String surveyId) async {
    final prefs = await SharedPreferences.getInstance();
    final answeredSurveys = prefs.getStringList('answeredSurveys') ?? [];
    final currentTime = DateTime.now().millisecondsSinceEpoch;
    answeredSurveys.removeWhere((e) => e.startsWith(surveyId));
    answeredSurveys.add('$surveyId:$currentTime');
    await prefs.setStringList('answeredSurveys', answeredSurveys);
  }
}
