import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kasih_cross_lingual_app/functions/PDF_viewer_widget.dart';
import 'package:path_provider/path_provider.dart';

class DailyCare extends StatefulWidget {
  const DailyCare({
    Key? key,
  }) : super(key: key);

  @override
  State<DailyCare> createState() => _DailyCareState();
}

class _DailyCareState extends State<DailyCare> {
  String dailyCare = "";

  @override
  void initState() {
    super.initState();
    fromAsset('assets/resource/daily_care.pdf', 'daily_care.pdf').then((f) {
      setState(() {
        dailyCare = f.path;
      });
    });
  }

  Future<File> fromAsset(String asset, String filename) async {
    // To open from assets, you can copy them to the app storage folder, and the access them "locally"
    Completer<File> completer = Completer();

    try {
      var dir = await getApplicationDocumentsDirectory();
      File file = File("${dir.path}/$filename");
      var data = await rootBundle.load(asset);
      var bytes = data.buffer.asUint8List();
      await file.writeAsBytes(bytes, flush: true);
      completer.complete(file);
    } catch (e) {
      throw Exception('Error parsing asset file!');
    }

    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    return PDFViewerWidget(path: dailyCare);
  }
}
