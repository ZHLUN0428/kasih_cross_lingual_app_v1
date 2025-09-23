import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/features/resources/presentation/widgets/taiyu_border.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TutorialPage extends StatefulWidget {
  const TutorialPage({Key? key}) : super(key: key);

  @override
  _TutorialPageState createState() => _TutorialPageState();
}

class _TutorialPageState extends State<TutorialPage> {
  // Define GlobalKeys for the tutorial steps
  final GlobalKey _swipeOverlayKey = GlobalKey();
  final GlobalKey _speakerButtonKey = GlobalKey();
  final GlobalKey _languageTilesKey = GlobalKey();
  final GlobalKey _taiTileKey = GlobalKey();
  final GlobalKey none = GlobalKey();

  // Sample data for Tutorial (replace with your actual tutorial data)
  final List<Map<String, String>> _tutorialCards = [
    {
      'urlImage': 'assets/resource/健保卡.png',
      'zh': '健保卡',
      'id': 'Kartu asuransi kesehatan',
      'en': 'health insurance IC card',
      'tai': '健保卡',
      'tailo': 'kian7-po2-khah4',
    },
  ];

  final Map<String, String> _tutorialDescriptions = {
    'swipeForNext': 'RES_CARD_TUTORIAL_1'.tr(),
    'speakerButton': 'RES_CARD_TUTORIAL_2'.tr(),
    'expandTailo': 'RES_CARD_TUTORIAL_3'.tr(),
    'tileReorderable': 'RES_CARD_TUTORIAL_4'.tr()
  };

  bool hasShowCaseStarted = false;
  bool isTaiExpanded = false;

  List<String> languageOrder = ['zh', 'id', 'en', 'tai'];

  @override
  void initState() {
    super.initState();
    _loadLanguageOrder();
  }

  Future<void> _loadLanguageOrder() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? savedOrder = prefs.getStringList('languageOrder');
    if (savedOrder != null && savedOrder.length == languageOrder.length) {
      setState(() {
        languageOrder = savedOrder;
      });
    }
  }

  Future<void> _saveLanguageOrder() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('languageOrder', languageOrder);
  }

  @override
  Widget build(BuildContext context) {
    double contextHeight = MediaQuery.of(context).size.height;
    double contextWidth = MediaQuery.of(context).size.width;

    return ShowCaseWidget(
      onFinish: Navigator.of(context).pop,
        builder: (context) {
          // Start the showcase after the first frame is rendered
          WidgetsBinding.instance.addPostFrameCallback(
            if (!hasShowCaseStarted) {
              hasShowCaseStarted = true;
              (_) => ShowCaseWidget.of(context).startShowCase([
                _swipeOverlayKey,
                _speakerButtonKey,
                _taiTileKey,
                _languageTilesKey,
              ]),
            }
          );

          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.red,
              flexibleSpace: Container(
                margin: EdgeInsets.only(top: contextHeight * 0.02),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.end, // Align buttons to the right
                  children: [
                    Expanded(
                      child: Container(
                        alignment: Alignment.centerLeft,
                        margin: const EdgeInsets.only(left: 10),
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_sharp,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                    ),
                    Container(
                      alignment: Alignment.center,
                      child: const Image(
                        image:
                            AssetImage("assets/backgrounds/Home_KasihLogo.png"),
                        height: 40, // Adjust the height as needed
                      ),
                    ),
                    Expanded(
                      child: Container(
                        alignment: Alignment.centerRight,
                        margin: EdgeInsets.only(right: contextHeight * 0.02),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment
                              .end, // Align buttons to the right
                          children: [
                            // Information Button
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            body: Showcase(
              key: _swipeOverlayKey,
              description: _tutorialDescriptions['swipeForNext'],
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    GestureDetector(
                      onHorizontalDragEnd: (_) {},
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10.0),
                        child: SizedBox(
                          width: contextWidth * 0.85,
                          height: contextHeight * 0.3, // Adjust as needed
                          child: Image.asset(
                            _tutorialCards[0]['urlImage']!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                  child: Text("Image not available"));
                            },
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: contextHeight * 0.02),
                    _buildReorderableLanguageTiles(context, 0),
                    SizedBox(
                      height: contextHeight * 0.02,
                    ),
                    SizedBox(height: contextHeight * 0.02),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
    );
  }

  Widget _buildReorderableLanguageTiles(BuildContext context, int index) {
    return Showcase(
      key: _languageTilesKey,
      description: _tutorialDescriptions['tileReorderable'],
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.88,
        child: ReorderableListView(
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
          children: languageOrder.asMap().entries.map((entry) {
            String language = entry.value;

            if (language == 'tai') {
              return _buildTaiLanguageTile(
                  key: ValueKey('tai_$index'),
                  context: context,
                  tileHeight: 60,
                  index: index,
                  taiTileKey: _taiTileKey,
                  speakerKey: _speakerButtonKey);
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
                tileHeight: 60,
                index: index,
              );
            }
          }).toList(),
        ),
      ),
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
    final fullSentence = _tutorialCards[index][language]!;

    return Padding(
      key: key,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Container(
        width: double.infinity,
        height: tileHeight,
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
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: () async {},
                icon: Icon(
                  icon,
                  color: iconColor,
                  size: 36,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaiLanguageTile(
      {required Key key,
      required BuildContext context,
      required double tileHeight,
      required int index,
      required GlobalKey taiTileKey,
      required GlobalKey speakerKey}) {
    final fullSentence = _tutorialCards[index]['tai']!;
    final tailoTranslation = _tutorialCards[index]['tailo'];

    return Showcase(
      key: taiTileKey,
      description: _tutorialDescriptions['expandTailo'],
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: AnimatedBorder(
          child: GestureDetector(
            onTap: () {
              setState(() {
                isTaiExpanded = !isTaiExpanded;
              });
            },
            child: Container(
              width: double.infinity,
              height: tileHeight,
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
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Showcase(
                          key: speakerKey,
                          description: _tutorialDescriptions['speakerButton'],
                          child: IconButton(
                            onPressed: () async {},
                            icon: const Icon(
                              Icons.volume_up,
                              color: Colors.orange,
                              size: 36,
                            ),
                          ),
                        ),
                      ],
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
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
      ),
    );
  }
}
