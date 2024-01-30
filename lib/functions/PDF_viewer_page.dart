import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class PDFViewerPage extends StatefulWidget {
  final String pdfAssetPath;
  const PDFViewerPage({super.key, required this.pdfAssetPath});

  @override
  State<PDFViewerPage> createState() => _PDFViewerPageState();
}

class _PDFViewerPageState extends State<PDFViewerPage> {
  String pdfAssetPath = "";
  @override
  void initState() {
    super.initState();
    String path = widget.pdfAssetPath;
    List pathList = widget.pdfAssetPath.split('/');

    fromAsset(path, pathList[pathList.length - 1]).then((f) {
      setState(() {
        pdfAssetPath = f.path;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: pdfAssetPath != ""
          ? PDFView(
              filePath: pdfAssetPath,
              enableSwipe: true,
              swipeHorizontal: true,
              autoSpacing: true,
              pageFling: false,
              pageSnap: true,
            )
          : const CircularProgressIndicator(),
    );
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
}
