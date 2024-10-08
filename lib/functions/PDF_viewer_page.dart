import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:kasih_cross_lingual_app/main.dart';
import 'package:path_provider/path_provider.dart';

// this function is deprived, feel free to remove it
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
    print(path);
    if (widget.pdfAssetPath.contains('daily')) {
      sendAnalytic('PDF', 'pdf_Name', 'Daily Care');
    } else if (widget.pdfAssetPath.contains('dementia')) {
      sendAnalytic('PDF', 'pdf_Name', 'Dementia Care');
    } else if (widget.pdfAssetPath.contains('wound')) {
      sendAnalytic('PDF', 'pdf_Name', 'Wound Care');
    }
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
}

class PDFScreen extends StatefulWidget {
  final String? path;

  const PDFScreen({super.key, this.path});

  @override
  // ignore: library_private_types_in_public_api
  _PDFScreenState createState() => _PDFScreenState();
}

class _PDFScreenState extends State<PDFScreen> with WidgetsBindingObserver {
  final Completer<PDFViewController> _controller =
      Completer<PDFViewController>();
  int? pages = 0;
  int? currentPage = 0;
  bool isReady = false;
  String errorMessage = '';
  int? totalPage = 0;

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);

    return Scaffold(
      body: Stack(
        children: <Widget>[
          PDFView(
            filePath: widget.path,
            enableSwipe: true,
            swipeHorizontal: true,
            autoSpacing: false,
            pageFling: true,
            pageSnap: true,
            defaultPage: currentPage!,
            fitPolicy: FitPolicy.BOTH,
            preventLinkNavigation:
                false, // if set to true the link is handled in flutter
            onRender: (pages) {
              setState(() {
                pages = pages;
                isReady = true;
              });
            },
            onError: (error) {
              setState(() {
                errorMessage = error.toString();
              });
            },
            onPageError: (page, error) {
              setState(() {
                errorMessage = '$page: ${error.toString()}';
              });
            },
            onViewCreated: (PDFViewController pdfViewController) {
              _controller.complete(pdfViewController);
            },
            onLinkHandler: (String? uri) {},
            onPageChanged: (int? page, int? total) {
              setState(() {
                currentPage = page;
                totalPage = total;
              });
            },
          ),
          errorMessage.isEmpty
              ? !isReady
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : Container()
              : Center(
                  child: Text(errorMessage),
                ),
          // page numbers
          Positioned(
            bottom: contextHeight * 0.03,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                "${currentPage! + 1} / ${totalPage!}",
                style: TextStyle(
                    fontSize: 24 / textScale, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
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
