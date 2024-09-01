import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

Future<void> addCarouselItemsToFirestore() async {
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  CollectionReference carouselRef = firestore.collection('carouselItems');

  // 定義需要添加到 Firestore 的資料
  List<Map<String, dynamic>> itemsToAdd = [
    // {
    //   "text": { // 這個項目的文字，可以是多語言
    //     "en": "Latest News",
    //     "zh": "最新消息",
    //     "id": "Berita Terbaru",
    //   },
    //   "imagePath": "assets/backgrounds/Home_news.png", // 這個項目的圖片路徑
    //   "actionType": "url", // 這個項目的動作類型，通常都是 url
    //   "url": { // 這個項目的 url，可以是多語言
    //     "en": "https://www.facebook.com/KasihAPP?mibextid=ZbWKwL",
    //     "zh": "https://www.facebook.com/KasihAPP?mibextid=ZbWKwL_zh",
    //     "id": "https://www.facebook.com/KasihAPP?mibextid=ZbWKwL_id"
    //   },
    //   "order": 2, // 這個項目的排序
    // },

    // 依照上方註解範例，你可以在這裡添加更多的項目，添加完後記得刪除
  ];

  // 將資料添加到 Firestore
  for (var item in itemsToAdd) {
    await carouselRef.add(item);
  }

  print("Items have been successfully added to Firestore.");
}

void main() async {
  // 確保在調用 Firebase 的方法之前已經初始化 Firebase
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  await addCarouselItemsToFirestore();
}
