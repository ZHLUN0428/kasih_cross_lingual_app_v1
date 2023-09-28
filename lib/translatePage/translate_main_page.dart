import 'package:flutter/material.dart';
import '/homePage/home_page.dart';
import '../control_page_index.dart';

class TranslateMainPage extends StatefulWidget {
  final IndexControl currentPage;
  const TranslateMainPage({super.key, required this.currentPage});
  @override
  State<TranslateMainPage> createState() => _TranslateMainPageState();
}

class _TranslateMainPageState extends State<TranslateMainPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            //language translate icon
            Card(
              child: Container(
                margin: const EdgeInsets.only(top: 10),
                alignment: Alignment.center,
                color: Colors.amber,
                width: MediaQuery.of(context).size.width * 0.9,
                height: MediaQuery.of(context).size.height * 0.05,
              ),
            ),
            //Enter Text here
            Container(
              // alignment:Alignment.center,
              margin: const EdgeInsets.only(top: 10),
              width: MediaQuery.of(context).size.width * 0.9,
              height: MediaQuery.of(context).size.height * 0.2,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Colors.grey[300],
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: 'Enter Text here...',
                  border: InputBorder.none,
                ),
              ),
            ),
            //Recent Translation
            Container(
              margin: const EdgeInsets.only(left: 10, top: 10, right: 10),
              child: Row(
                children: <Widget>[
                  const Text(
                    'Recent Translation',
                    style: TextStyle(fontSize: 20),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.schedule),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            //Recent Translation history
            Container(
              alignment: Alignment.center,
              child: Container(
                margin: const EdgeInsets.only(top: 10),
                width: MediaQuery.of(context).size.width * 0.9,
                height: MediaQuery.of(context).size.height * 0.4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.0),
                  color: Colors.pink[50],
                ),
                child: Column(
                  children: <Widget>[
                    Container(),
                    Container(),
                    Container(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//try to use stack method
// class _TranslateMainPageState extends State<TranslateMainPage> {
//   Widget build(BuildContext context) {
//     return Scaffold(
//       // appBar: AppBar(
//       //
//       // ),
//       body: Stack(
//         children: <Widget>[
//           Positioned(
//             // top:98,
//             left:23,
//             child: Container(
//               color: Colors.amber,
//               width: 366,
//               height: 48,
//             ),
//           ),
//           Positioned(
//             // top:165,
//             left:18,
//             child: Container(
//               color: Colors.blue,
//               width: 371,
//               height:421,
//             ),
//           ),
//           Positioned(
//             // top:608,
//             left:23,
//             child: Container(
//               color: Colors.red,
//               width: 367,
//               height:206,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
