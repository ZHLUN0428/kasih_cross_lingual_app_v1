import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:kasih_cross_lingual_app/resourcePage/searchPage/services/pdf_services.dart';

class SearchService {
  static Future<void> searchInPdfs(
    BuildContext context,
    String searchText,
    Future<void> Function(String) saveSearchQuery,
    Function(List<Map<String, String>>) onResults,
    Function(bool) onLoading,
  ) async {
    if (searchText.isEmpty) {
      _showResult(context, 'Please enter text to search.');
      return;
    }

    final startTime = DateTime.now();
    await saveSearchQuery(searchText);
    final saveSearchTime = DateTime.now();
    print('Save search query took ${saveSearchTime.difference(startTime).inMilliseconds} ms');

    onLoading(true);

    bool isChinese = _isChinese(searchText);
    List<String> pdfFiles = isChinese
        ? PDFService.pdfFiles.where((file) => file != 'resource/dementia_care.pdf').toList()
        : PDFService.pdfFiles.where((file) => file != 'resource/dementia_care_zh.pdf').toList();

    print(pdfFiles);
    List<Map<String, dynamic>> pdfDataList = [];
    for (String pdfFile in pdfFiles) {
      final ByteData data = await rootBundle.load('assets/$pdfFile');
      final List<int> bytes = data.buffer.asUint8List();
      PdfDocument document = PdfDocument(inputBytes: bytes);
      pdfDataList.add({'name': pdfFile, 'bytes': bytes, 'document': document});
    }

    final receivePort = ReceivePort();
    await Isolate.spawn(_searchInPdfsIsolate, receivePort.sendPort);

    final sendPort = await receivePort.first as SendPort;
    final responsePort = ReceivePort();

    sendPort.send([searchText, pdfDataList, responsePort.sendPort]);

    final results = await responsePort.first as List<Map<String, dynamic>>;

    List<Map<String, String>> searchResults = [];

    for (var result in results) {
      String pdfFile = result['name'];
      List<int> bytes = result['bytes'];
      int firstPageIndex = result['firstPageIndex'];

      final Directory directory = await getApplicationDocumentsDirectory();
      final String path = directory.path;
      final String outputFileName = pdfFile.split('/').last.replaceAll('.pdf', '_output.pdf');
      // final String outputFileName = pdfFile;
      final File file = File('$path/$outputFileName');
      await file.writeAsBytes(bytes);

      String title = '';
      String image = '';
      if (pdfFile.contains('daily_care')) {
        title = "RES_CARE_SKILLS".tr();
        image = "assets/backgrounds/general_caring.png";
      } else if (pdfFile.contains('dementia_care')) {
        title = "RES_CARE_DEMENPATIENTS".tr();
        image = "assets/backgrounds/taking_care.png";
      } else if (pdfFile.contains('wound_care')) {
        title = "HOME_WOUND_CARE_TXT".tr();
        image = "assets/backgrounds/wound_care.jpg";
      }
      searchResults.add({
        'title': title,
        'path': file.path,
        'image': image,
        'pageIndex': firstPageIndex.toString(),
      });
    }

    final endTime = DateTime.now();
    final duration = endTime.difference(startTime);
    print('Total search process took ${duration.inMilliseconds} ms');

    if (searchResults.isEmpty) {
      _showResult(context, 'The text is not found in any of the documents.');
    } else {
      onResults(searchResults);
    }

    onLoading(false);
  }

  static Future<void> highlightPdf(List<String> args) async {
    final String pdfPath = args[0];
    final String searchText = args[1];

    final highlightStartTime = DateTime.now();

    // Load PDF from the file system
    final File file = File(pdfPath);
    final bytes = await file.readAsBytes();
    PdfDocument document = PdfDocument(inputBytes: bytes);

    // Extract text and find the search text positions
    PdfTextExtractor extractor = PdfTextExtractor(document);
    List<MatchedItem> findResult = extractor.findText([searchText]);

    // Highlight the found text in the PDF
    if (findResult.isNotEmpty) {
      for (MatchedItem item in findResult) {
        PdfPage page = document.pages[item.pageIndex];
        page.graphics.save();
        // page.graphics.setTransparency(0.5);
        // page.graphics.drawRectangle(bounds: item.bounds, brush: PdfBrushes.green);
        // page.graphics.restore();
      }

      // Save the updated PDF
      List<int> updatedBytes = await document.save();
      await file.writeAsBytes(updatedBytes);
      document.dispose();
      print("PDF updated with highlights at path: $pdfPath");
    } else {
      print("No text found to highlight in the PDF.");
    }

    final highlightEndTime = DateTime.now();
    print('Highlighting text for $pdfPath took ${highlightEndTime.difference(highlightStartTime).inMilliseconds} ms');
  }

  static void _searchInPdfsIsolate(SendPort sendPort) async {
    final receivePort = ReceivePort();
    sendPort.send(receivePort.sendPort);

    final message = await receivePort.first as List;
    final searchText = message[0] as String;
    final pdfDataList = message[1] as List<Map<String, dynamic>>;
    final replyPort = message[2] as SendPort;

    final numIsolates = 4; // Number of isolates to use
    final isolatePorts = List<SendPort?>.filled(numIsolates, null);
    final isolateReceivePorts = List<ReceivePort?>.filled(numIsolates, null);
    for (int i = 0; i < numIsolates; i++) {
      isolateReceivePorts[i] = ReceivePort();
      await Isolate.spawn(_pdfProcessingIsolate, isolateReceivePorts[i]!.sendPort);
      isolatePorts[i] = await isolateReceivePorts[i]!.first as SendPort;
    }

    final results = <Map<String, dynamic>>[];
    final tasks = List<Future>.filled(pdfDataList.length, Future.value(null));
    for (int i = 0; i < pdfDataList.length; i++) {
      final portIndex = i % numIsolates;
      final responsePort = ReceivePort();
      isolatePorts[portIndex]!.send([searchText, pdfDataList[i], responsePort.sendPort]);
      tasks[i] = responsePort.first.then((result) {
        if (result != null) {
          results.add(result as Map<String, dynamic>);
        }
      });
    }
    print(results);
    await Future.wait(tasks);
    replyPort.send(results);
  }

  static void _pdfProcessingIsolate(SendPort sendPort) async {
    final receivePort = ReceivePort();
    sendPort.send(receivePort.sendPort);

    await for (final message in receivePort) {
      final searchText = message[0] as String;
      final pdfData = message[1] as Map<String, dynamic>;
      final replyPort = message[2] as SendPort;

      List<int> bytes = pdfData['bytes'];
      PdfDocument document = pdfData['document'] as PdfDocument;
      PdfTextExtractor extractor = PdfTextExtractor(document);

      final searchStartTime = DateTime.now();
      bool found = false;
      int firstPageIndex = -1;

      for (int i = 0; i < document.pages.count; i++) {
        String text = extractor.extractText(startPageIndex: i, endPageIndex: i);
        if (_boyerMoore(text, searchText) != -1) {
          found = true;
          firstPageIndex = i;
          break;
        }
      }

      final searchEndTime = DateTime.now();
      print('Text search took ${searchEndTime.difference(searchStartTime).inMilliseconds} ms');

      if (found) {
        replyPort.send({
          'name': pdfData['name'],
          'bytes': bytes,
          'firstPageIndex': firstPageIndex,
        });
      } else {
        replyPort.send(null);
      }

      document.dispose();
    }
  }

  static int _boyerMoore(String text, String pattern) {
    final int n = text.length;
    final int m = pattern.length;
    if (m == 0) return 0;
    final Map<String, int> badChar = {};

    for (int i = 0; i < m; i++) {
      badChar[pattern[i]] = i;
    }

    int s = 0;
    while (s <= (n - m)) {
      int j = m - 1;

      while (j >= 0 && pattern[j] == text[s + j]) {
        j--;
      }

      if (j < 0) {
        return s;
      } else {
        s += (j - (badChar[text[s + j]] ?? -1)).clamp(1, m);
      }
    }

    return -1;
  }

  static bool _isChinese(String text) {
    final chineseRegex = RegExp(r'[\u4e00-\u9fff]');
    return chineseRegex.hasMatch(text);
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
