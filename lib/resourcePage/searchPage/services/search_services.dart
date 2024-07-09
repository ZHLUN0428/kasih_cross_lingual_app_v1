import 'dart:io';
import 'package:easy_localization/easy_localization.dart';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/services/pdf_services.dart';

class SearchService {
  static Future<void> searchInPdfs(
    BuildContext context,
    String searchText, 
    Future<void> Function(String) saveSearchQuery, 
    Function(List<Map<String, String>>) onResults, 
    Function(bool) onLoading
  ) async {
    if (searchText.isEmpty) {
      _showResult(context, 'Please enter text to search.');
      return;
    }

    await saveSearchQuery(searchText);

    onLoading(true);

    bool textFound = false;
    List<Map<String, String>> searchResults = [];

    for (String pdfFile in PDFService.pdfFiles) {
      PdfDocument document = PdfDocument(inputBytes: await PDFService.readDocumentData(pdfFile));
      PdfTextExtractor extractor = PdfTextExtractor(document);
      List<MatchedItem> findResult = extractor.findText([searchText]);
      List<List<dynamic>> data = [
        [
          "RES_CARE_SKILLS".tr(),
          "assets/backgrounds/general_caring.png",
        ],
        [
          "RES_CARE_DEMENPATIENTS".tr(),
          "assets/backgrounds/taking_care.png",
        ],
        [
          "HOME_WOUND_CARE_TXT".tr(),
          "assets/backgrounds/wound_care.jpg",
        ],
      ];

      if (findResult.isNotEmpty) {
        textFound = true;
        int firstPageIndex = findResult.first.pageIndex;
        for (MatchedItem item in findResult) {
          PdfPage page = document.pages[item.pageIndex];
          page.graphics.save();
          page.graphics.setTransparency(0.5);
          page.graphics.drawRectangle(bounds: item.bounds, brush: PdfBrushes.yellow);
          page.graphics.restore();
        }
        List<int> bytes = await document.save();
        final Directory directory = await getApplicationDocumentsDirectory();
        final String path = directory.path;
        final String outputFileName = pdfFile.split('/').last.replaceAll('.pdf', '_output.pdf');
        final File file = File('$path/$outputFileName');
        await file.writeAsBytes(bytes);
        String title = '';
        String image = '';
        if (pdfFile.contains('daily_care')) {
          title = data[0][0];
          image = data[0][1];
        } else if (pdfFile.contains('dementia_care')) {
          title = data[1][0];
          image = data[1][1];
        } else if (pdfFile.contains('wound_care')) {
          title = data[2][0];
          image = data[2][1];
        }
        searchResults.add({
          'title': title,
          'path': file.path,
          'image': image,
          'pageIndex': firstPageIndex.toString(),
        });
      }
      document.dispose();
    }

    if (!textFound) {
      _showResult(context, 'The text is not found in any of the documents.');
    } else {
      onResults(searchResults);
    }

    onLoading(false);
  }

  static void _showResult(BuildContext context, String text) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Find Text'),
          content: Scrollbar(
            child: SingleChildScrollView(
              child: Text(text),
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            )
          ],
        );
      },
    );
  }
}
