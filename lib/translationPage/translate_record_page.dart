import 'package:flutter/material.dart';

const List<String> dropDownList = <String>[
  'Indonesian',
  'Chinese',
  'Taiwanese',
  'English',
];

class RecordPage extends StatefulWidget {
  const RecordPage({super.key});
  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  final TextEditingController textTranslateTextController =
      TextEditingController();
  String dropDownLeft = "English";
  String dropDownRight = "Chinese";
  void swapLanguage() {
    setState(() {
      final temp = dropDownLeft;
      dropDownLeft = dropDownRight;
      dropDownRight = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Translate'),
        ),
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                Container(
                  margin:
                      const EdgeInsets.only(top: 10.0, left: 20.0, right: 20.0),
                  alignment: Alignment.center,
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.05,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Align(
                          alignment: Alignment.center,
                          child: DropdownButton<String>(
                            value: dropDownLeft,
                            items: dropDownList.map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            onChanged: (String? value) {
                              setState(() {
                                value!;
                              });
                            },
                            underline: Container(
                              decoration: const BoxDecoration(
                                border: Border(
                                    bottom:
                                        BorderSide(color: Colors.transparent)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.compare_arrows_sharp),
                        onPressed: swapLanguage,
                      ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.center,
                          child: DropdownButton<String>(
                            value: dropDownRight,
                            items: dropDownList.map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            onChanged: (String? value) {
                              setState(() {
                                value!;
                              });
                            },
                            underline: Container(
                              decoration: const BoxDecoration(
                                border: Border(
                                    bottom:
                                        BorderSide(color: Colors.transparent)),
                              ),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                Container(
                  margin:
                      const EdgeInsets.only(top: 10.0, left: 20.0, right: 20.0),
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.0),
                    color: Colors.grey[300],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8.0),
                          child: Text(
                            dropDownLeft,
                            style: const TextStyle(
                                fontSize: 16.0, color: Colors.red),
                          )),
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.3,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8.0,
                            vertical: 4.0,
                          ),
                          child: TextField(
                            controller: textTranslateTextController,
                            decoration: const InputDecoration(
                              hintText: 'Enter Text here...',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.only(left: 10.0),
                            ),
                            style: const TextStyle(fontSize: 16.0),
                            maxLines: null,
                          ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(right: 16.0),
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          onPressed: () {},
                          icon: const Icon(
                            Icons.volume_up,
                            color: Color.fromRGBO(217, 102, 102, 1.0),
                          ),
                        ),
                      ),
                      Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8.0),
                          child: Text(
                            dropDownRight,
                            style: const TextStyle(
                                fontSize: 16.0, color: Colors.red),
                          )),
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.3,
                      ),
                      Container(
                        margin: const EdgeInsets.only(right: 16.0),
                        alignment: Alignment.centerRight,
                        width: double.infinity,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            IconButton(
                              onPressed: () {},
                              icon: const Icon(
                                Icons.grade,
                                color: Color.fromRGBO(217, 102, 102, 1.0),
                              ),
                            ),
                            IconButton(
                              onPressed: () {},
                              icon: const Icon(
                                Icons.content_copy,
                                color: Color.fromRGBO(217, 102, 102, 1.0),
                              ),
                            ),
                            IconButton(
                              onPressed: () {},
                              icon: const Icon(
                                Icons.volume_up,
                                color: Color.fromRGBO(217, 102, 102, 1.0),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
