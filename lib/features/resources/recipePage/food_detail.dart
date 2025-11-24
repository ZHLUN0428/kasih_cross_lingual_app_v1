import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
//import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/features/resources/presentation/send_analytics_function.dart';
import 'package:kasih_cross_lingual_app/app/appBar.dart';  // For Kasih App Bar


class FoodDetailPage extends StatefulWidget {
  const FoodDetailPage({super.key, required this.foodRecipes});
  final Map<String, dynamic> foodRecipes;

  @override
  State<FoodDetailPage> createState() => _FoodDetailPageState();
}

class _FoodDetailPageState extends State<FoodDetailPage> {

  // FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  // Future<void> sendAnalytic(
  //     String name, String? eventName, String? eventId) async {
  //   eventName != null
  //       ? await analytics.logEvent(
  //           name: name,
  //           parameters: <String, dynamic>{
  //             eventName: eventId,
  //           },
  //         )
  //       : await analytics.logEvent(
  //           name: name,
  //         );

  //   debugPrint(name);
  //   debugPrint('log analytics event succeeded');
  // }

  @override
  Widget build(BuildContext context) {
    final String currentLanguageCode = context.locale.languageCode; // 獲取當前語言代碼，背景語言切換時，會自動build過，所以可以使用final
    double contextHeight = MediaQuery.of(context).size.height;
    double contextWidth = MediaQuery.of(context).size.width;
    String foodTitle = currentLanguageCode == 'zh' ? '食物名稱' : 'Nama Makanan';
    String ingredientTitle = currentLanguageCode == 'zh' ? '成分' : 'Elemen';
    String seasoningTitle = currentLanguageCode == 'zh' ? '調味料' : 'Bumbu';
    String recipeTitle = currentLanguageCode == 'zh' ? '食譜鏈結' : 'Tautan Resep';
    String primaryLanguage = widget.foodRecipes['ind_name'],
        primaryIngredient = widget.foodRecipes["ind_ingredient"],
        primarySeasoning = widget.foodRecipes["ind_seasoning"];
    if (currentLanguageCode == "zh") {
      primaryLanguage = widget.foodRecipes['zh_name'];
      primaryIngredient = widget.foodRecipes['ingredient'];
      primarySeasoning = widget.foodRecipes['seasoning'];
    }
    sendAnalytic('台灣菜譜', 'food_name', widget.foodRecipes['zh_name']);

    return Scaffold(
      appBar: buildAppBar(context, subtitle: "HOME_DISH_TXT".tr()),
      resizeToAvoidBottomInset: false,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: contextWidth * 0.04, vertical: contextHeight * 0.02),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: contextHeight * 0.30, // 佔螢幕 30%
                  width: double.infinity,
                  child: Image.asset(
                    widget.foodRecipes['img'],
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(height: contextHeight * 0.02),
                Text(
                  foodTitle,
                  style: TextStyle(
                      fontSize: contextHeight * 0.025,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(height: contextHeight * 0.01),
                Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: 0.0, horizontal: contextWidth * 0.05),
                  child: Text(
                    primaryLanguage,
                    style: TextStyle(
                      fontSize: contextHeight * 0.02,
                    ),
                  ),
                ),
                SizedBox(height: contextHeight * 0.02),
                // Main Ingredient Section
                Text(
                  ingredientTitle,
                  style: TextStyle(
                      fontSize: contextHeight * 0.025,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(height: contextHeight * 0.01),
                Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: 0.0, horizontal: contextWidth * 0.05),
                  child: Text(
                    primaryIngredient,
                    style: TextStyle(fontSize: contextHeight * 0.02),
                  ),
                ),
                if (primarySeasoning.isNotEmpty) ...[
                  // Seasoning Section
                  SizedBox(height: contextHeight * 0.02),
                  Text(
                    seasoningTitle,
                    style: TextStyle(
                        fontSize: contextHeight * 0.025,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: contextHeight * 0.01),
                  Padding(
                    padding: EdgeInsets.symmetric(
                        vertical: 0.0, horizontal: contextWidth * 0.05),
                    child: Text(
                      primarySeasoning,
                      style: TextStyle(fontSize: contextHeight * 0.02),
                    ),
                  ),
                ],
                // Link Section
                SizedBox(height: contextHeight * 0.08),
                Center(
                  child: TextButton(
                  onPressed: () async {
                    final uri = Uri.parse(widget.foodRecipes['yt_link']!);
                    await launchUrl(uri);
                  },
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all(Colors.yellow),
                    minimumSize: MaterialStateProperty.all(Size(
                        contextWidth * 0.4,
                        contextHeight * 0.06)), // 设置按钮的宽度和高度
                  ),
                  child: Text(
                    recipeTitle,
                    style: TextStyle(
                        fontSize: contextHeight * 0.025, color: Colors.black),
                  ),
                ),
              ),
              SizedBox(height: contextHeight * 0.02),
            ],
          ),
        ),
      ),
    );
  }
}
