import 'package:flutter/material.dart';
import 'package:swipable_stack/swipable_stack.dart';
import '../wordCardPage/Wcard.dart';

class WordCard extends StatefulWidget {
  final WCard wCard;

  const WordCard({super.key, required this.wCard});

  @override
  State<WordCard> createState() => _WordCardState();
}

class _WordCardState extends State<WordCard> {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(widget.wCard.urlImage),
            fit: BoxFit.cover,
            alignment: const Alignment(-0.3, 0),
          ),
        ),
      ),
    );
  }
}
