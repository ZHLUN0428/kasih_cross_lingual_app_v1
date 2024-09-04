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
    /*
      Args: 
        1.PdfPath=pdf Relative Path
        2.searchText = Text to be searched
        3.pageIndex = Starting page to perform highlighting

      Output: Hihlighted Pdf saved to input Path

    */
    final String pdfPath = args[0];
    final String searchText = args[1];
    final int pageIndex = int.parse(args[2]);  

    final File file = File(pdfPath);
    final Uint8List bytes = await file.readAsBytes();

    PdfDocument document = PdfDocument(inputBytes: bytes);

    final pageCount = document.pages.count;

    const batchSize = 300;
    PdfTextExtractor extractor = PdfTextExtractor(document);
    // Create a list to hold the results
    List<MatchedItem> allFindResults = [];

    //Batch Find in PDF text and save found info
    Future<List<MatchedItem>> processBatch(int startPage, int endPage,PdfTextExtractor extractor) async {
      List<MatchedItem> findResult = [];
      for (int i = startPage; i < endPage; i++) {
        String pageText = extractor.extractText(startPageIndex: i, endPageIndex: i);
        String lowerCasePageText = pageText.toLowerCase(); // Convert extracted text to lowercase
        
        // Find all occurrences of the search text in the extracted text
        if (lowerCasePageText.contains(searchText.toLowerCase())) {
          findResult.addAll(extractor.findText([searchText], startPageIndex: i, endPageIndex: i));
        }
      }
      return findResult;
    }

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
    }

    //Highlight Every Found text based on their inmfo(text & bound)
    for (var item in allFindResults) {
      PdfPage page = document.pages[item.pageIndex];
      page.graphics.save();
      page.graphics.setTransparency(0.5);
      page.graphics.drawRectangle(bounds: item.bounds, brush: PdfBrushes.yellow);
      page.graphics.restore();
    }

    List<int> updatedBytes = await document.save();
    await file.writeAsBytes(updatedBytes);
    document.dispose();
  }

}