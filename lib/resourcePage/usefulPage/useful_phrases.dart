import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kasih_cross_lingual_app/resourcePage/usefulPage/daily_care_list.dart';
import 'package:kasih_cross_lingual_app/resourcePage/usefulPage/personal_list.dart';
import '../resource_main_page.dart';
import '../../control_page_and_auth.dart';

class UsefulPhrases extends StatefulWidget {
  const UsefulPhrases({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;
  @override
  State<UsefulPhrases> createState() => _UsefulPhrasesState();
}

class _UsefulPhrasesState extends State<UsefulPhrases> {
  final double listMargin = 20.0.w;

  @override
  Widget build(BuildContext context) {
    List<List<dynamic>> data = [
      [
        "Title",
        "assets/backgrounds/daily_care.png",
        () {
          Widget itemHolder = DailyCareList(
            currentPage: widget.currentPage,
          );
          widget.currentPage.pagePush(context.widget, itemHolder);
        }
      ],
      [
        "Title",
        "assets/backgrounds/daily_care.png",
        () {
          print("i");
        }
      ],
      [
        "Title",
        "assets/backgrounds/daily_care.png",
        () {
          print("i");
        }
      ],
    ];
    // build here
    // context here ()
    List<Widget> _body = [
      for (int i = 0; i < data.length; i++)
        InkWell(
          onTap: data[i][2],
          child: Card(
            elevation: 0, // 陰影效果
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Stack(
              children: [
                ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Color.fromRGBO(
                        206, 59, 59, 0.3), // RGB color with 30% opacity
                    BlendMode.srcOver, // This blend mode overlays the color
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(data[i][1]), //img
                        fit: BoxFit.cover,
                      ),
                    ),
                    height: 120, // card height
                  ),
                ),
                Positioned.fill(
                  //position a child widget in a stack
                  child: Center(
                    child: Text(
                      data[i][0],
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
    ];
    return Column(
      children: _body,
    );
  }

  Widget buildListItem(
      String title, Color color, String imagePath, Function()? onTap) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 0, // 陰影效果
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Stack(
          children: [
            ColorFiltered(
              colorFilter: const ColorFilter.mode(
                Color.fromRGBO(206, 59, 59, 0.3), // RGB color with 30% opacity
                BlendMode.srcOver, // This blend mode overlays the color
              ),
              child: Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(imagePath), //img
                    fit: BoxFit.cover,
                  ),
                ),
                height: 120, // card height
              ),
            ),
            Positioned.fill(
              //position a child widget in a stack
              child: Center(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24,
                    color: Colors.white,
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
