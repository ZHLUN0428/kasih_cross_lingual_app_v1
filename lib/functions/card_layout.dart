import 'dart:io';
import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/functions/play_language_voice.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CardsLayout extends StatefulWidget {
  final List<Map<String, String>> cards;
  final int currentIndex;
  final Function(int) onIndexChanged;
  final SwiperController swiperController;
  final double contextWidth;
  final double imageHeight;
  final double tileHeight;
  final AudioPlayerService audioPlayerService;

  const CardsLayout({
    Key? key,
    required this.cards,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.swiperController,
    required this.contextWidth,
    required this.imageHeight,
    required this.tileHeight,
    required this.audioPlayerService,
  }) : super(key: key);

  @override
  _CardsLayoutState createState() => _CardsLayoutState();
}

class _CardsLayoutState extends State<CardsLayout> {
  static const int infinitePagesCount = 10000;
  late PageController _pageController;

  // Track expanded state only for "tai" tile
  bool isTaiExpanded = false;

  // List to maintain the order of languages
  List<String> languageOrder = ['zh', 'id', 'en', 'tai'];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: infinitePagesCount ~/ 2);
    _loadLanguageOrder();
  }

  // Load the saved language order from SharedPreferences
  Future<void> _loadLanguageOrder() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? savedOrder = prefs.getStringList('languageOrder');
    if (savedOrder != null && savedOrder.length == languageOrder.length) {
      setState(() {
        languageOrder = savedOrder;
      });
    }
  }

  // Save the current language order to SharedPreferences
  Future<void> _saveLanguageOrder() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('languageOrder', languageOrder);
  }

  @override
  Widget build(BuildContext context) {
    final double betweenSpacingHeight = widget.imageHeight * 0.125;

    return PageView.builder(
      controller: _pageController,
      itemBuilder: (context, index) {
        final realIndex = index % widget.cards.length;

        return SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Image Section
              ClipRRect(
                borderRadius: BorderRadius.circular(10.0),
                child: SizedBox(
                  width: widget.contextWidth * 0.85,
                  height: widget.imageHeight,
                  child: Image.file(
                    File(widget.cards[realIndex]['urlImage']!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: betweenSpacingHeight),
              // Language Tiles Section
              _buildReorderableLanguageTiles(context, realIndex),
            ],
          ),
        );
      },
      itemCount: infinitePagesCount,
      onPageChanged: (index) {
        final realIndex = index % widget.cards.length;
        widget.onIndexChanged(realIndex);
      },
    );
  }

  Widget _buildReorderableLanguageTiles(BuildContext context, int index) {
    return ReorderableListView(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      onReorder: (oldIndex, newIndex) async {
        setState(() {
          if (newIndex > oldIndex) {
            newIndex -= 1;
          }
          final String language = languageOrder.removeAt(oldIndex);
          languageOrder.insert(newIndex, language);
        });
        await _saveLanguageOrder();
      },
      children: languageOrder.map((language) {
        if (language == 'tai') {
          return _buildTaiLanguageTile(
            key: ValueKey('tai_$index'),
            context: context,
            tileHeight: widget.tileHeight,
            index: index,
          );
        } else {
          IconData icon;
          Color iconColor;
          switch (language) {
            case 'zh':
              icon = Icons.volume_up;
              iconColor = Colors.red;
              break;
            case 'id':
              icon = Icons.volume_up;
              iconColor = Colors.blue;
              break;
            case 'en':
              icon = Icons.volume_up;
              iconColor = Colors.green;
              break;
            // case 'hakka':
            //   icon = Icons.volume_up;
            //   iconColor = Colors.purple;
            //   break;
            default:
              icon = Icons.volume_up;
              iconColor = Colors.grey;
          }
          return _buildLanguageTile(
            key: ValueKey('${language}_$index'),
            context: context,
            language: language,
            icon: icon,
            iconColor: iconColor,
            tileHeight: widget.tileHeight,
            index: index,
          );
        }
      }).toList(),
    );
  }

  Widget _buildLanguageTile({
    required Key key,
    required BuildContext context,
    required String language,
    required IconData icon,
    required Color iconColor,
    required double tileHeight,
    required int index,
  }) {
    final fullSentence = widget.cards[index][language]!;

    return Padding(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            key: key,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Language Text
              Expanded(
                child: Text(
                  fullSentence,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              // Play Voice Icon
              IconButton(
                onPressed: () async {
                  await widget.audioPlayerService
                      .playLanguageVoice(language, index, widget.cards);
                },
                icon: Icon(
                  icon,
                  color: iconColor,
                  size: 36,
                ),
              ),
              // Drag Handle
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaiLanguageTile({
    required Key key,
    required BuildContext context,
    required double tileHeight,
    required int index,
  }) {
    final fullSentence = widget.cards[index]['tai']!;
    final tailoTranslation = widget.cards[index]['tailo'];

    return Padding(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: AnimatedBorder(
        isPulsating: !isTaiExpanded, // Pulsate when not expanded
        child: GestureDetector(
          onTap: () {
            setState(() {
              isTaiExpanded = !isTaiExpanded; // Toggle expanded state
            });
          },
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          fullSentence,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          await widget.audioPlayerService
                              .playLanguageVoice("tai", index, widget.cards);
                        },
                        icon: const Icon(
                          Icons.volume_up,
                          color: Colors.orange,
                          size: 36,
                        ),
                      ),
                    ],
                  ),
                  AnimatedSwitcher(
                    duration:
                        const Duration(milliseconds: 500), // Suitable duration
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SizeTransition(
                          sizeFactor: animation,
                          axisAlignment: -1.0,
                          child: child,
                        ),
                      );
                    },
                    child: isTaiExpanded
                        ? Padding(
                            key: const ValueKey('expanded'), // Unique key
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              tailoTranslation ?? "No Tailo available",
                              style: const TextStyle(
                                  fontSize: 14, color: Colors.black87),
                            ),
                          )
                        : const SizedBox(
                            key: ValueKey('collapsed'),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AnimatedBorder extends StatefulWidget {
  final Widget child;
  final bool isPulsating; // Controls whether the border should pulsate

  const AnimatedBorder({
    Key? key,
    required this.child,
    this.isPulsating = true,
  }) : super(key: key);

  @override
  _AnimatedBorderState createState() => _AnimatedBorderState();
}

class _AnimatedBorderState extends State<AnimatedBorder>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1), // Duration of one pulsate cycle
      vsync: this,
    );

    _opacityAnimation = Tween<double>(begin: 0.2, end: 0.6).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.isPulsating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedBorder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPulsating && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.isPulsating && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isPulsating) {
      return AnimatedBuilder(
        animation: _opacityAnimation,
        builder: (context, child) {
          return CustomPaint(
            painter: _PulsatingBlueBorderPainter(_opacityAnimation.value),
            child: widget.child,
          );
        },
      );
    } else {
      return widget.child; // No border when not pulsating
    }
  }
}

class _PulsatingBlueBorderPainter extends CustomPainter {
  final double opacity;

  _PulsatingBlueBorderPainter(this.opacity);

  @override
  void paint(Canvas canvas, Size size) {
    final double borderWidth = 3.0; // Thickness of the border

    final Paint paint = Paint()
      ..color = Colors.lightBlue.withOpacity(opacity) // Lighter blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    final RRect rRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(12),
    );

    canvas.drawRRect(rRect, paint);
  }

  @override
  bool shouldRepaint(_PulsatingBlueBorderPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}
