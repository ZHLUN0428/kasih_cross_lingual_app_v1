import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class HighlightService{

  static Future<void> highlightPdfAsync(String pdfPath, String searchText, int pageIndex,Set<String> highlightedPdfs,Map<String, bool> pdfHighlightStatus) async {
    await compute(HighlightService.highlightPdf, [pdfPath, searchText, pageIndex.toString()]);  // Pass pageIndex as a string
    highlightedPdfs.add(pdfPath);
    pdfHighlightStatus[pdfPath] = true;
  }

  static Future<void> highlightPdf(List<String> args) async {
    final String pdfPath = args[0];
    final String searchText = args[1];
    final int pageIndex = int.parse(args[2]);  

    // final highlightStartTime = DateTime.now();

    // final loadStartTime = DateTime.now();
    final File file = File(pdfPath);
    final Uint8List bytes = await file.readAsBytes();

    PdfDocument document = PdfDocument(inputBytes: bytes);
    // final loadEndTime = DateTime.now();
    // print('Loading PDF took ${loadEndTime.difference(loadStartTime).inMilliseconds} ms');
    final pageCount = document.pages.count;

    const batchSize = 300;
    PdfTextExtractor extractor = PdfTextExtractor(document);
    // Create a list to hold the results
    List<MatchedItem> allFindResults = [];

    Future<List<MatchedItem>> processBatch(int startPage, int endPage,PdfTextExtractor extractor) async {
      List<MatchedItem> findResult = [];
      for (int i = startPage; i < endPage; i++) {
        findResult.addAll(extractor.findText([searchText], startPageIndex: i, endPageIndex: i));
      }
      return findResult;
    }


    // final extractStartTime = DateTime.now();
    List<Future<List<MatchedItem>>> batchFutures = [];
    for (int i = pageIndex; i < pageCount; i += batchSize) {
      final endPage = (i + batchSize > pageCount) ? pageCount : i + batchSize;
      batchFutures.add(processBatch(i, endPage,extractor));
    }

    // Wait for all batches to complete
    List<List<MatchedItem>> batchResults = await Future.wait(batchFutures);

    // Combine results from all batches
    for (var batchResult in batchResults) {
      allFindResults.addAll(batchResult);
      // for (var item in batchResult) {
      //   print("Matched text: ${item.text}, Page: ${item.pageIndex}, Bounds: ${item.bounds}");
      // }
    }
    // final extractEndTime = DateTime.now();
    // print('Extracting text took ${extractEndTime.difference(extractStartTime).inMilliseconds} ms');

    // Measure the time to highlight text
    // final highlightStartTimeHighlight = DateTime.now();
    for (var item in allFindResults) {
      PdfPage page = document.pages[item.pageIndex];
      page.graphics.save();
      page.graphics.setTransparency(0.5);
      page.graphics.drawRectangle(bounds: item.bounds, brush: PdfBrushes.yellow);
      page.graphics.restore();
    }
    // final highlightEndTimeHighlight = DateTime.now();
    // print('Highlighting text took ${highlightEndTimeHighlight.difference(highlightStartTimeHighlight).inMilliseconds} ms');

    // Measure the time to save the PDF
    // final saveStartTime = DateTime.now();
    List<int> updatedBytes = await document.save();
    await file.writeAsBytes(updatedBytes);
    document.dispose();
    // final saveEndTime = DateTime.now();
    // print('Saving PDF took ${saveEndTime.difference(saveStartTime).inMilliseconds} ms');

    // final highlightEndTime = DateTime.now();
    // print('Total highlighting process for $pdfPath took ${highlightEndTime.difference(highlightStartTime).inMilliseconds} ms');
  }

}