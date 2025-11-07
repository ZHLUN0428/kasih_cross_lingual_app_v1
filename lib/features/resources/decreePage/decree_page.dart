import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
//import 'package:kasih_cross_lingual_app/main.dart';
//import '../../controls/control_page_and_auth.dart';
import 'package:kasih_cross_lingual_app/features/resources/presentation/PDF_viewer_page.dart';
import 'package:kasih_cross_lingual_app/features/resources/presentation/send_analytics_function.dart';
import 'package:kasih_cross_lingual_app/app/appBar.dart';  // For Kasih App Bar

class RelatedDecree extends StatefulWidget {
  //final IndexControl currentPage;
  const RelatedDecree({super.key});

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
    return Scaffold(
      appBar: buildAppBar(context, subtitle: "RES_DECREE_TXT".tr()),
      resizeToAvoidBottomInset: false,
      body: ListView.separated(
        itemCount: pdfItems.length,
        separatorBuilder: (context, index) {
          return SizedBox(height: contextHeight * 0.01); // card space
        },
        itemBuilder: (context, index) {
          return buildListItem(pdfItems[index][0], pdfItems[index][1]);
        },
      )
    );
  }

  Widget buildListItem(String title, String decreeUrl) {
    double contextHeight = MediaQuery.of(context).size.height;
    double contextWidth = MediaQuery.of(context).size.width;
    double textScale = MediaQuery.of(context).textScaler.scale(1);
    return Container(
        margin: EdgeInsets.only(
            top: contextHeight * 0.02,
            left: contextWidth * 0.05,
            right: contextWidth * 0.05),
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
            RegExp regExp = RegExp(r'\/([a-zA-Z0-9_]+)\.pdf$');
            String? decreeId = regExp.firstMatch(decreeUrl)?.group(1);
            sendAnalytic('相關法令', 'language', decreeId);
            // Widget widgetHolder = PDFScreen(path: decreeUrl);
            // widget.currentPage.pagePush(context.widget, widgetHolder);
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PDFScreen(path: decreeUrl)),
            );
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
