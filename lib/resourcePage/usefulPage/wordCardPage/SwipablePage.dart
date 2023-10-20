import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:kasih_cross_lingual_app/resourcePage/usefulPage/wordCardPage/wordCard.dart';
import '../../../controls/control_page_and_auth.dart';
import 'package:card_swiper/card_swiper.dart';

class SwipableCards extends StatefulWidget {
  const SwipableCards({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;

  @override
  State<SwipableCards> createState() => _SwipableCardsState();
}

class _SwipableCardsState extends State<SwipableCards> {
  // TODO: data list storage
  final List<Map<String, String>> cards = [
    {
      'urlImage': 'assets/resource/ok蹦.png',
    },
    {
      'urlImage': 'assets/resource/不舒服嗎.png',
    },
    // Add more card data here
  ];

//swipable card, for more config chack out 'card_swiper' package
  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    return Swiper(
      itemWidth: contextWidth * 0.80,
      itemHeight: contextHeight * 0.22,
      itemBuilder: (BuildContext context, int index) {
        return WordCard(urlImage: cards[index]['urlImage']!);
      },
      itemCount: cards.length,
      layout: SwiperLayout.STACK,
    );
  }
}
