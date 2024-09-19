import 'dart:io';
import 'dart:ui';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class HighlightService {
  static Future<List<dynamic>> highlightPdf(
    String pdfPath,
    List<dynamic> highlights,
    String outputPdfPath,
  ) async {
    // Load the original PDF
    final document = PdfDocument(inputBytes: File(pdfPath).readAsBytesSync());
    Set<int> pages = {};
    // Iterate through each highlight in the list
    for (var highlight in highlights) {
      var pageNumber = highlight['page']; // Get the page number
      var coordinates = highlight['coordinates']; // Get the coordinates
      pages.add(pageNumber);
      PdfPage page = document.pages[pageNumber - 1];
      double highlightWidth = coordinates['x1'] - coordinates['x0'];
      double highlightHeight = coordinates['y0'] - coordinates['y1'];
      page.graphics.save();
      page.graphics.setTransparency(0.5); // Set transparency to 50%
      page.graphics.drawRectangle(
        bounds: Rect.fromLTWH(
          coordinates['x0'],
          coordinates['y1'],
          highlightWidth,
          highlightHeight,
        ),
        brush: PdfBrushes.yellow, // Use yellow color for highlighting
      );
      page.graphics.restore();
    }

    // Save the document with highlights
    List<int> updatedBytes = document.saveSync();
    File(outputPdfPath).writeAsBytesSync(updatedBytes);

    // Close the document
    document.dispose();

    print('PDF successfully highlighted and saved at: $outputPdfPath');
    return pages.toList();
  }
}
