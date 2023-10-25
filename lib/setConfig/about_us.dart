import 'package:flutter/material.dart';
import '../controls/control_page_and_auth.dart';

class AboutUs extends StatefulWidget {
  final IndexControl currentPage;
  const AboutUs({super.key, required this.currentPage});

  @override
  State<AboutUs> createState() => _AboutUsState();
}

class _AboutUsState extends State<AboutUs> {
  @override
  Widget build(BuildContext context) {
    double contextHeight = MediaQuery.of(context).size.height;
    return SingleChildScrollView(
      child: Column(children: [
        Container(
            decoration: const BoxDecoration(color: Colors.blue),
            child: IconButton(
              icon: Image.asset("assets/backgrounds/mi2sLogo.png"),
              onPressed: () {},
            )),
        Container(
          // team descriptions
          child: Row(children: [Container()]),
        )
      ]),
    );
  }
}
