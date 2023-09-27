import 'package:flutter/material.dart';
import '/homePage/homePage.dart';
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
      body:SingleChildScrollView(
        child: Column(
          children: <Widget>[
            //language translate icon
            Card(
              child: Container(
                margin:const EdgeInsets.only(top:10),
                alignment:Alignment.center,
                color: Colors.amber,
                width: MediaQuery.of(context).size.width*0.9,
                height:MediaQuery.of(context).size.height*0.05,
              ),
            ),
            //input your text here
            Container(
              // alignment:Alignment.center,
              margin:const EdgeInsets.only(top:10),
              width: MediaQuery.of(context).size.width*0.9,
              height:MediaQuery.of(context).size.height*0.2,
              decoration:BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color:Colors.pink[50],
              ),
              child:const TextField(
                decoration:InputDecoration(
                  hintText: 'Enter Text here...',
                  border:InputBorder.none,
                ),
              ),
            ),
            //Recent Translation mark
            Container(
              margin:const EdgeInsets.only(left:5,top:10,right:5),
              child: const Row(
                children:<Widget>[
                  Text(
                    'Recent Translation',
                    style: TextStyle(fontSize: 20),
                  ),
                  Spacer(),
                  Padding(padding: EdgeInsets.all(8.0),
                      child: Icon(Icons.schedule)
                  ),
                ],
              ),
            ),
            //Recent Translation history
            Container(
              alignment: Alignment.center,
              child: Card(
                child: Container(
                  margin:const EdgeInsets.only(top:5),
                  color: Colors.blue,
                  width: MediaQuery.of(context).size.width*0.9,
                  height:MediaQuery.of(context).size.height*0.4,
                  child: ListView(
                    padding: const EdgeInsets.all(8),
                    children: <Widget>[
                      ListView(
                        padding:const EdgeInsets.all(8),
                        shrinkWrap: true,
                        children: const <Widget>[
                          ListTile(
                              title: Text('phrase1')
                          ),
                          ListTile(
                            title: Text('phrase2'),
                          ),
                          ListTile(
                              title: Text('phrase3')
                          ),
                        ],
                      ),
                    ],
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
