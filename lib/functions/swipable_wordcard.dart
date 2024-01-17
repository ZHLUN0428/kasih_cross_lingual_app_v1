import 'package:flutter/material.dart';

class WordCard extends StatelessWidget {
  final String urlImage;

  const WordCard({required this.urlImage, super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              blurRadius: 5,
              offset: const Offset(0, 0),
              spreadRadius: 1,
            )
          ],
          image: DecorationImage(
            image: AssetImage(urlImage), // the path to get image
            fit: BoxFit.contain,
            alignment: const Alignment(0.5, 0),
          ),
        ),
      ),
    );
  }
}
