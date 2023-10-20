// https://medium.com/codechai/flutter-tinder-like-swipe-cards-2c189ca516eb
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kasih_cross_lingual_app/resourcePage/usefulPage/wordCardPage/Wcard.dart';
import 'package:kasih_cross_lingual_app/resourcePage/usefulPage/wordCardPage/wordCard.dart';
import '../../../controls/control_page_and_auth.dart';

class SwipableCards extends StatefulWidget {
  const SwipableCards({Key? key, required this.currentPage}) : super(key: key);
  final IndexControl currentPage;

  @override
  State<SwipableCards> createState() => _SwipableCardsState();
}

class _SwipableCardsState extends State<SwipableCards> {
  final card = const WCard(
    index: 0,
    urlImage:
        'https://cdn.loveandlemons.com/wp-content/uploads/2019/12/tofu.jpg',
  );

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16),
        child: WordCard(wCard: card),
      ),
    );

    // structure: stack -> positioned -> draggable -> card
  }
}
