import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../controls/control_page_and_auth.dart';

class RelatedDecree extends StatefulWidget {
  final IndexControl currentPage;
  const RelatedDecree({Key? key, required this.currentPage}) : super(key: key);

  @override
  State<RelatedDecree> createState() => _RelatedDecreeState();
}

class _RelatedDecreeState extends State<RelatedDecree> {
  String decreeIdnPdf = "";
  String decreeEnPdf = "";
  String decreeTiPdf = "";
  String decreeYuePdf = "";

  @override
  void initState() {
    super.initState();
    fromAsset('assets/decrees/decree_id.pdf', 'decree_id.pdf').then((f) {
      setState(() {
        decreeIdnPdf = f.path;
      });
    });
    fromAsset('assets/decrees/decree_en.pdf', 'decree_en.pdf').then((f) {
      setState(() {
        decreeEnPdf = f.path;
      });
    });
    fromAsset('assets/decrees/decree_ti.pdf', 'decree_ti.pdf').then((f) {
      setState(() {
        decreeTiPdf = f.path;
      });
    });
    fromAsset('assets/decrees/decree_yue.pdf', 'decree_yue.pdf').then((f) {
      setState(() {
        decreeYuePdf = f.path;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    double contextHeight = MediaQuery.of(context).size.height;
    List<List<dynamic>> pdfItems = [
      ["RES_DECREE_IDN_BTN".tr(), decreeIdnPdf],
      ["RES_DECREE_EN_BTN".tr(), decreeEnPdf],
      ["RES_DECREE_TI_BTN".tr(), decreeTiPdf],
      ["RES_DECREE_YUE_BTN".tr(), decreeYuePdf]
    ];
    return ListView.separated(
      itemCount: pdfItems.length,
      separatorBuilder: (context, index) {
        return SizedBox(height: contextHeight * 0.02); // card space
      },
      itemBuilder: (context, index) {
        return buildListItem(pdfItems[index][0], pdfItems[index][1]);
      },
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

  Widget buildListItem(String title, String decreeUrl) {
    double contextWidth = MediaQuery.of(context).size.width;
    double textScale = MediaQuery.of(context).textScaler.scale(1);
    return Container(
        margin: EdgeInsets.only(
            left: contextWidth * 0.05, right: contextWidth * 0.05),
        height: 120, // card height
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
              splashFactory: InkSparkle.splashFactory,
              backgroundColor: Colors.white,
              foregroundColor: Colors.red[100]),
          onPressed: () {
            Widget widgetHolder = PDFScreen(path: decreeUrl);
            widget.currentPage.pagePush(context.widget, widgetHolder);
          },
          child: Row(
            children: [
              // text config
              Expanded(
                child: Center(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 24 / textScale, // text size
                      color: Colors.black, //text color
                    ),
                  ),
                ),
              ),
              //image config
            ],
          ),
        ));
  }
}

class PDFScreen extends StatefulWidget {
  final String? path;

  const PDFScreen({Key? key, this.path}) : super(key: key);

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

  @override
  Widget build(BuildContext context) {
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
                )
        ],
      ),
    );
  }
}
