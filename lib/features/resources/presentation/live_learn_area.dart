import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kasih_cross_lingual_app/features/download/presentation/download_page.dart';
// import 'package:kasih_cross_lingual_app/function/server_timeout_dialog.dart';
import 'package:kasih_cross_lingual_app/core/update/update_assets_service.dart';
import 'package:provider/provider.dart';
import '../function/play_language_voice.dart';
import 'useful_phrases.dart';
// import 'resourcePage/liveLearningPage/caringTipsPage/caring_tips.dart';
// import 'controls/control_page_and_auth.dart';

class LiveLearnArea extends StatefulWidget {
  const LiveLearnArea({super.key});

  @override
  State<LiveLearnArea> createState() => _ResourcePageState();
}

class _ResourcePageState extends State<LiveLearnArea> {
  @override
  Widget build(BuildContext context) {
    final updateAssetsService = Provider.of<UpdateAssetsService>(context);
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    // final double textScale = MediaQuery.of(context).textScaler.scale(1);
    final double listMargin = contextWidth * 0.04;
    final audioPlayerService = AudioPlayerService();
    //buildListItem(String title, Color color, String imagePath,
    //Function()? onTap, double textScale)
    // 改成用這邊新增
    Future<void> _navigateToDownloadAndThen(Widget targetPage) async {
      bool downloadSuccess = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DownloadPage(),
        ),
      );

      if (downloadSuccess && updateAssetsService.assetsIsUpToDate.value) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => targetPage),
        );
      }
    }

    void _navigateToUsefulPhrases() async {
      if (!updateAssetsService.hasAssets && updateAssetsService.serverError) {
        // ServerTimeoutDialog.showTimeoutDialog(context, 'asset');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server Timeout while fetching asset")),
        );
        return;
      }
      if (!updateAssetsService.assetsIsUpToDate.value) {
        await _navigateToDownloadAndThen(
          UsefulPhrases(path: ['phrases'], audioPlayerService: audioPlayerService),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => UsefulPhrases(path: ['phrases'], audioPlayerService: audioPlayerService)),
        );
      }
    }

    void _navigateToSentences() async {
      if (!updateAssetsService.hasAssets && updateAssetsService.serverError) {
        // ServerTimeoutDialog.showTimeoutDialog(context, 'asset');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server Timeout while fetching asset")),
        );
        return;
      }
      if (!updateAssetsService.assetsIsUpToDate.value ||
          updateAssetsService.isCheckingMetadata) {
        await _navigateToDownloadAndThen(
          UsefulPhrases(path: ['sentences'], audioPlayerService: audioPlayerService),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => UsefulPhrases(path: ['sentences'], audioPlayerService: audioPlayerService)),
        );
      }
    }

    List<List<dynamic>> cardItems = [
      [
        "RES_MAIN_CARE".tr(),
        Colors.white,
        "assets/backgrounds/caring_tips.png",
        () {
          // 點擊卡片時，導航到目標頁面
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("${"RES_MAIN_CARE".tr()} - Under Construction")),
          );
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(builder: (context) => const CaringTips()),
          // );
        }
      ],
      [
        "RES_MAIN_PHRASES".tr(),
        Colors.white,
        "assets/backgrounds/useful_phrases.png",
        () {
          _navigateToUsefulPhrases();
        }
      ],
      [
        "RES_SENTENCE_TXT".tr(),
        Colors.white,
        "assets/backgrounds/useful_phrases.png",
        () {
          _navigateToSentences();
        }
      ],
    ];
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
      ),
      body: Container(
        margin: EdgeInsets.only(left: listMargin, right: listMargin),
        child: ListView.separated(
          itemCount: cardItems.length, // card number
          separatorBuilder: (context, index) {
            return SizedBox(height: contextHeight * 0.01); // card space
          },
          // build card(名稱，顏色，圖片路徑)
          itemBuilder: (context, index) {
            return buildListItem(cardItems[index][0], cardItems[index][1],
                cardItems[index][2], cardItems[index][3]);
          },
        ),
      ),
    );
  }

  Widget buildListItem(
      String title, Color color, String imagePath, Function()? onTap) {
    final double contextHeight = MediaQuery.of(context).size.height;
    double textScale = MediaQuery.of(context).textScaler.scale(1);
    return InkWell(
      onTap: onTap, // 調用傳入的 onTap 函數
      child: Card(
        elevation: 4, // 陰影
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Container(
          padding: const EdgeInsets.only(left: 10, right: 10),
          decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.all(Radius.circular(10))),

          height: 120, // card height
          child: Row(
            children: [
              // text config
              Expanded(
                child: Center(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 24 / textScale, // text size
                      color: Colors.black, //text color
                    ),
                  ),
                ),
              ),
              //image config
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
