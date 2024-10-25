import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/main.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:kasih_cross_lingual_app/controls/control_page_and_auth.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class FoodDetailPage extends StatefulWidget {
  const FoodDetailPage({super.key, required this.foodRecipes});
  final Map<String, dynamic> foodRecipes;

  @override
  State<FoodDetailPage> createState() => _FoodDetailPageState();
}

class _FoodDetailPageState extends State<FoodDetailPage> {
  @override
  Widget build(BuildContext context) {
    double contextHeight = MediaQuery.of(context).size.height;
    double contextWidth = MediaQuery.of(context).size.width;
    String foodTitle =
        IndexControl.languageTag == 'zh' ? '食物名稱' : 'nama makanan';
    String ingredientTitle = IndexControl.languageTag == 'zh' ? '成分' : 'Elemen';
    String recipeTitle =
        IndexControl.languageTag == 'zh' ? '食譜鏈結' : 'Tautan resep';
    String primaryLanguage = widget.foodRecipes['ind_name'],
        primaryIngredient = widget.foodRecipes["ind_ingredient"];
    if (IndexControl.languageTag == "zh") {
      primaryLanguage = widget.foodRecipes['zh_name'];
      primaryIngredient = widget.foodRecipes['ingredient'];
    }
    sendAnalytic('台灣菜譜', 'food_name', widget.foodRecipes['zh_name']);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        toolbarHeight: MediaQuery.of(context).size.height * 0.08,
        leading: Padding(
          padding: EdgeInsets.only(
              bottom: contextHeight * 0.05, left: contextWidth * 0.03), // 調整位置
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white), // 返回箭頭
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        flexibleSpace: Container(
          margin: EdgeInsets.only(top: contextHeight * 0.02),
          child: Container(
            alignment: Alignment.center,
            child: const Image(
              image: AssetImage("assets/backgrounds/Home_KasihLogo.png"),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: contextWidth * 0.04, vertical: contextHeight * 0.02),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image(
                image: AssetImage(widget.foodRecipes['img']),
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              SizedBox(height: contextHeight * 0.02),
              Text(
                foodTitle,
                style: TextStyle(
                    fontSize: contextHeight * 0.03,
                    fontWeight: FontWeight.bold),
              ),
              SizedBox(height: contextHeight * 0.02),
              Padding(
                padding: EdgeInsets.symmetric(
                    vertical: 0.0, horizontal: contextWidth * 0.05),
                child: Text(
                  primaryLanguage,
                  style: TextStyle(
                    fontSize: contextHeight * 0.025,
                  ),
                ),
              ),
              SizedBox(height: contextHeight * 0.02),
              Text(
                ingredientTitle,
                style: TextStyle(
                    fontSize: contextHeight * 0.03,
                    fontWeight: FontWeight.bold),
              ),
              SizedBox(height: contextHeight * 0.02),
              Padding(
                padding: EdgeInsets.symmetric(
                    vertical: 0.0, horizontal: contextWidth * 0.05),
                child: Text(
                  primaryIngredient,
                  style: TextStyle(fontSize: contextHeight * 0.025),
                ),
              ),
              SizedBox(height: contextHeight * 0.1),
              Center(
                child: TextButton(
                  onPressed: () async {
                    final uri = Uri.parse(widget.foodRecipes['yt_link']!);
                    await launchUrl(uri);
                  },
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all(Colors.yellow),
                    minimumSize: MaterialStateProperty.all(Size(
                        contextWidth * 0.5,
                        contextHeight * 0.08)), // 设置按钮的宽度和高度
                  ),
                  child: Text(
                    recipeTitle,
                    style: TextStyle(
                        fontSize: contextHeight * 0.03, color: Colors.black),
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
