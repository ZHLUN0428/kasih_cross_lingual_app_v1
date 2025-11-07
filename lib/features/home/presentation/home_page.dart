import 'dart:async';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

// 功能卡示範仍保留音樂播放器
import 'package:kasih_cross_lingual_app/features/resources/musicPlayerPage/music_player_redesign.dart';

// ★ 既有頁面
import 'package:kasih_cross_lingual_app/features/home/presentation/1955_line_contact_page.dart'
    show LineContactPage;
import 'package:kasih_cross_lingual_app/features/resources/SocialResourcesPage/social_resources.dart'
    show SocialResources;
import 'package:kasih_cross_lingual_app/features/resources/recipePage/food_layer.dart'
    show FoodLayerPage;

// ★ 新增：導入 HomeCareResources 與 CareType
import 'package:kasih_cross_lingual_app/features/resources/presentation/home_care_resources.dart'
    show HomeCareResources, CareType;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int carouselIndex = 0;
  late PageController _pageController;
  Timer? _timer;

  late final List<_CarouselItem> carouselItems;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);

    // 跑馬燈項目（都用 Navigator.push(MaterialPageRoute(...))）
    carouselItems = [
      _CarouselItem(
        textKey: "HOME_NEWS_TXT",
        image: "assets/backgrounds/Home_news.png",
        onTap: (ctx) {
          Navigator.push(
            ctx,
            MaterialPageRoute(
              builder: (_) => const ExternalLinkPage(
                url: "https://www.facebook.com/share/1A9hyGENPo/",
                titleKey: "HOME_NEWS_TXT",
              ),
            ),
          );
        },
      ),
      _CarouselItem(
        textKey: "HOME_CAROUS_1955_TXT",
        image: "assets/1955/image.png",
        onTap: (ctx) {
          Navigator.push(
            ctx,
            MaterialPageRoute(builder: (_) => LineContactPage()),
          );
        },
      ),
      _CarouselItem(
        textKey: "HOME_EMERG_TELEPHONE_TXT",
        image: "assets/backgrounds/Home_emerg_phoneList.png",
        onTap: (ctx) {
          Navigator.push(
            ctx,
            MaterialPageRoute(builder: (_) => const SocialResources()),
          );
        },
      ),
      _CarouselItem(
        textKey: "HOME_DISH_TXT",
        image: "assets/backgrounds/Home_dish.png",
        onTap: (ctx) {
          Navigator.push(
            ctx,
            MaterialPageRoute(builder: (_) => const FoodLayerPage()),
          );
        },
      ),
    ];

    // 自動輪播
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_pageController.hasClients) {
        final nextPage = (carouselIndex + 1) % carouselItems.length;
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
          // 跑馬燈 (PageView) + 可點擊導向
          SizedBox(
            height: carouselHeight,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) => setState(() => carouselIndex = index),
              itemCount: carouselItems.length,
              itemBuilder: (context, index) {
                final item = carouselItems[index];
                return GestureDetector(
                  onTap: () => item.onTap(context),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        fit: BoxFit.cover,
                        colorFilter: ColorFilter.mode(
                          Colors.black.withOpacity(0.4),
                          BlendMode.darken,
                        ),
                        image: AssetImage(item.image),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        item.textKey.tr(),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28 / textScale,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // 指示點（可點擊跳頁）
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < carouselItems.length; i++)
                GestureDetector(
                  onTap: () {
                    _pageController.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Container(
                    height: 10,
                    width: 10,
                    margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: carouselIndex == i ? Colors.red : Colors.grey,
                    ),
                  ),
                ),
            ],
          ),

          // 功能標題
          Container(
            margin: const EdgeInsets.only(top: 20, bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16),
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

          // 功能卡片
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      // ▶ 居家日常照護：直接開 daily_care.pdf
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
                              MaterialPageRoute(
                                builder: (_) => const HomeCareResources(
                                  initialOpen: CareType.daily,
                                ),
                              ),
                            );
                          },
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
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: contextHeight * 0.02),
                  Row(
                    children: [
                      // ▶ 傷口照護：直接開 wound_care.pdf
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
                              MaterialPageRoute(
                                builder: (_) => const HomeCareResources(
                                  initialOpen: CareType.wound,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(width: bottomItemMargin),
                      // ▶ 失智照護：跳語言選擇（中/印）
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
                              MaterialPageRoute(
                                builder: (_) => const HomeCareResources(
                                  initialOpen: CareType.dementia,
                                ),
                              ),
                            );
                          },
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
    double width,
    double height,
    String imagePath,
    String title,
    double borderRadius,
    VoidCallback onPressed,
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
                  style: const TextStyle(
                    color: Color(0xFF3E454F),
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

class _CarouselItem {
  final String textKey;
  final String image;
  final void Function(BuildContext) onTap;

  _CarouselItem({
    required this.textKey,
    required this.image,
    required this.onTap,
  });
}

/// 使用 push 方式導到這個頁面，再由此頁負責以外部瀏覽器開啟連結。
class ExternalLinkPage extends StatefulWidget {
  final String url;
  final String? titleKey; // 可傳入 i18n key 作為 AppBar 標題
  const ExternalLinkPage({super.key, required this.url, this.titleKey});

  const ExternalLinkPage.facebookNews({super.key})
      : url = "https://www.facebook.com/share/1A9hyGENPo/",
        titleKey = "HOME_NEWS_TXT";

  @override
  State<ExternalLinkPage> createState() => _ExternalLinkPageState();
}

class _ExternalLinkPageState extends State<ExternalLinkPage> {
  bool _launched = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      final uri = Uri.parse(widget.url);
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        setState(() => _error = "Failed to open: ${widget.url}");
      } else {
        setState(() => _launched = true);
      }
    } catch (e) {
    setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.titleKey?.tr() ?? 'Link';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: _error != null
            ? Text(_error!, style: const TextStyle(color: Colors.red))
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(_launched
                      ? 'Opening external browser...'
                      : 'Preparing to open link...'),
                  const SizedBox(height: 8),
                  Text(widget.url, style: const TextStyle(fontSize: 12)),
                ],
              ),
      ),
    );
  }
}
