import 'dart:async';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:kasih_cross_lingual_app/features/resources/musicPlayerPage/music_player_redesign.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int carouselIndex = 0;
  late PageController _pageController;
  Timer? _timer;

  // 靜態跑馬燈項目
  final List<Map<String, dynamic>> carouselItems = [
    {
      "text": "HOME_NEWS_TXT", // 新增新聞跑馬燈
      "image": "assets/backgrounds/Home_news.png",
    },
    {
      "text": "HOME_CAROUS_1955_TXT",
      "image": "assets/1955/image.png",
    },
    {
      "text": "HOME_EMERG_TELEPHONE_TXT",
      "image": "assets/backgrounds/Home_emerg_phoneList.png",
    },
    {
      "text": "HOME_DISH_TXT",
      "image": "assets/backgrounds/Home_dish.png",
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);

    // 自動輪播
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_pageController.hasClients) {
        int nextPage = (carouselIndex + 1) % carouselItems.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    final double carouselHeight = contextHeight * 0.3;
    final double bottomItemMargin = contextWidth * 0.04;
    final double cardWidth = contextWidth * 0.43;
    final double cardHeight = contextHeight * 0.15;

    return Scaffold(
      body: Column(
        children: [
          // 🔹 跑馬燈 (PageView)
          SizedBox(
            height: carouselHeight,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() => carouselIndex = index);
              },
              itemCount: carouselItems.length,
              itemBuilder: (context, index) {
                final item = carouselItems[index];
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withOpacity(0.4),
                        BlendMode.darken,
                      ),
                      image: AssetImage(item["image"]),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      item["text"].toString().tr(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28 / textScale,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // 🔹 指示點
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < carouselItems.length; i++)
                Container(
                  height: 10,
                  width: 10,
                  margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: carouselIndex == i ? Colors.red : Colors.grey,
                  ),
                ),
            ],
          ),

          // 功能標題
          Container(
            margin: const EdgeInsets.only(top: 20, bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16), // 🔹 左右留空隙
            alignment: Alignment.centerLeft,
            child: Text(
              "HOME_FEAT_TXT".tr(),
              style: TextStyle(
                fontFamily: "Roboto",
                fontSize: 24 / textScale,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // 🔹 功能卡片
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16), // 🔹 整體左右留空隙
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildFeatureCard(
                          cardWidth,
                          cardHeight,
                          "assets/backgrounds/Home_dailyCare.png",
                          "HOME_DAILY_CARE_TXT".tr(),
                          bottomItemMargin,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const MusicPlayerPage()),
                            );
                          }
                        ),
                      ),
                      SizedBox(width: bottomItemMargin),
                      Expanded(
                        child: _buildFeatureCard(
                          cardWidth,
                          cardHeight,
                          "assets/backgrounds/musicPlayer.png",
                          "RES_MUSIC_PLAYER".tr(),
                          bottomItemMargin,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const MusicPlayerPage()),
                            );
                          }
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: contextHeight * 0.02),
                  Row(
                    children: [
                      Expanded(
                        child: _buildFeatureCard(
                          cardWidth,
                          cardHeight,
                          "assets/backgrounds/Home_woundCare.png",
                          "HOME_WOUND_CARE_TXT".tr(),
                          bottomItemMargin,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const MusicPlayerPage()),
                            );
                          }
                        ),
                      ),
                      SizedBox(width: bottomItemMargin),
                      Expanded(
                        child: _buildFeatureCard(
                          cardWidth,
                          cardHeight,
                          "assets/backgrounds/Home_dementiaCare.png",
                          "HOME_DEMENTIA_CARE_TXT".tr(),
                          bottomItemMargin,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const MusicPlayerPage()),
                            );
                          }
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(
      double width, double height, String imagePath, String title, double borderRadius, VoidCallback onPressed
  ) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.red[200],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          splashFactory: InkSparkle.splashFactory,
        ),
        onPressed: onPressed,
        child: Stack(
          children: [
            Positioned(
              bottom: height * 0.05,
              right: 0,
              child: SizedBox(
                height: height * 0.6,
                width: width * 0.5,
                child: Opacity(
                  opacity: 0.5,
                  child: Image.asset(imagePath, fit: BoxFit.contain),
                ),
              ),
            ),
            Positioned(
              top: height * 0.1,
              left: 0,
              child: SizedBox(
                height: height * 0.6,
                width: width * 0.8,
                child: Text(
                  title,
                  style: TextStyle(
                    color: const Color(0xFF3E454F),
                    fontSize: 20,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
