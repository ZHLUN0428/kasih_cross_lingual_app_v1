import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'food_detail.dart';
import 'package:kasih_cross_lingual_app/app/appBar.dart';  // For Kasih App Bar

class FoodLayerPage extends StatefulWidget {
  const FoodLayerPage({super.key});

  //final IndexControl currentPage;

  @override
  State<FoodLayerPage> createState() => _FoodLayerPageState();
}

class _FoodLayerPageState extends State<FoodLayerPage> {
  late Future<List<Map<String, dynamic>>> _cardItems;

  @override
  void initState() {
    super.initState();
    _cardItems = _loadFoodItems();
  }

  Future<List<Map<String, dynamic>>> _loadFoodItems() async {
    final String response = await rootBundle.loadString('assets/recipe.json');
    final List<dynamic> data = json.decode(response);
    return data.map((item) => item as Map<String, dynamic>).toList();
  }

  @override
  Widget build(BuildContext context) {
    final String currentLanguageCode = context.locale.languageCode; // 獲取當前語言代碼，背景語言切換時，會自動build過，所以可以使用final
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double listMargin = contextWidth * 0.04;

    return Scaffold(
      appBar: buildAppBar(context, subtitle: "HOME_DISH_TXT".tr()),
      resizeToAvoidBottomInset: false,
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _cardItems,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            final cardItems = snapshot.data!;
            return Container(
              margin: EdgeInsets.only(left: listMargin, right: listMargin),
              child: ListView.separated(
                  itemCount: cardItems.length, // Include the special card
                  separatorBuilder: (context, index) {
                    return SizedBox(height: contextHeight * 0.01); // card space
                  },
                  itemBuilder: (context, index) {
                    final item = cardItems[index];
                    String primaryLanguage = item['ind_name'],
                        secondaryLanguage = item["zh_name"];
                    if (currentLanguageCode == "zh") {
                      primaryLanguage = item['zh_name'];
                      secondaryLanguage = item['ind_name'];
                    }
                    return buildListItem(
                      primaryLanguage,
                      secondaryLanguage,
                      Colors.white,
                      item['img'],
                      () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    FoodDetailPage(
                              foodRecipes: item,
                            ),
                            transitionDuration: Duration.zero, // 移除動畫的時間設定
                            reverseTransitionDuration:
                                Duration.zero, // 返回動畫也設為 0
                          ),
                        );
                      },
                      isSpecialCard: false,
                    );
                  }),
            );
          }
        },
      ),
    );
  }

  Widget buildListItem(String zhName, String indName, Color color,
      String imagePath, Function()? onTap,
      {bool isSpecialCard = false}) {
    final double contextHeight = MediaQuery.of(context).size.height;
    double textScale = MediaQuery.of(context).textScaler.scale(1);
    return InkWell(
      onTap: () {
        onTap?.call();
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Container(
          padding: const EdgeInsets.only(left: 10, right: 10),
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
          ),
          height: 120,
          child: Row(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        zhName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22 / textScale,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        indName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16 / textScale,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.02,
              ),
              Container(
                width: contextHeight * 0.12,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(imagePath),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
