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
    Set<String> filters,
  ) async {
    print(filters);
    if (searchText.isEmpty) {
      showResult(context, 'Please enter text to search.');
      return;
    }
    await saveSearchQuery(searchText);
    onLoading(true);

    bool isChinese = _isChinese(searchText);
    List<String> pdfFiles = isChinese
        ? PDFService.pdfFiles
            .where((file) => file != 'resource/dementia_care.pdf')
            .toList()
        : PDFService.pdfFiles
            .where((file) => file != 'resource/dementia_care_zh.pdf')
            .toList();

    //{'HOME_DAILY_CARE_TXT'.tr(),'HOME_DEMENTIA_CARE_TXT'.tr(),'HOME_WOUND_CARE_TXT'.tr()}
    print(pdfFiles);
    if (!filters.contains('HOME_DAILY_CARE_TXT'.tr())) {
      pdfFiles.remove('resource/daily_care.pdf');
    }
    if (!filters.contains('HOME_DEMENTIA_CARE_TXT'.tr())) {
      pdfFiles.remove('resource/dementia_care.pdf');
      pdfFiles.remove('resource/dementia_care_zh.pdf');
    }
    if (!filters.contains('HOME_WOUND_CARE_TXT'.tr())) {
      pdfFiles.remove('resource/wound_care.pdf');
    }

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
      final String outputFileName =
          pdfFile.split('/').last.replaceAll('.pdf', '_output.pdf');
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

    // final endTime = DateTime.now();
    // final duration = endTime.difference(startTime);
    // print('Total search process took ${duration.inMilliseconds} ms');

    if (searchResults.isEmpty) {
      showResult(context, 'RES_SEARCH_NOT_FOUND_BODY'.tr());
      onResults([]);
    } else {
      onResults(searchResults);
    }

    onLoading(false);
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
      await Isolate.spawn(
          _pdfProcessingIsolate, isolateReceivePorts[i]!.sendPort);
      isolatePorts[i] = await isolateReceivePorts[i]!.first as SendPort;
    }

    final results = <Map<String, dynamic>>[];
    final tasks = List<Future>.filled(pdfDataList.length, Future.value(null));
    for (int i = 0; i < pdfDataList.length; i++) {
      final portIndex = i % numIsolates;
      final responsePort = ReceivePort();
      isolatePorts[portIndex]!
          .send([searchText, pdfDataList[i], responsePort.sendPort]);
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

      // final searchStartTime = DateTime.now();
      bool found = false;
      int firstPageIndex = -1;

      for (int i = 0; i < document.pages.count; i++) {
        String text = extractor.extractText(startPageIndex: i, endPageIndex: i);
        if (_boyerMoore(text.toLowerCase(), searchText.toLowerCase()) != -1) {
          found = true;
          firstPageIndex = i;
          break;
        }
      }

      // final searchEndTime = DateTime.now();
      // print('Text search took ${searchEndTime.difference(searchStartTime).inMilliseconds} ms');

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

  static void showResult(BuildContext context, String text) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.red[50], // Light reddish background color
          title: Text(
            'RES_SEARCH_NOT_FOUND_TITLE'.tr(),
            style: TextStyle(color: Colors.red), // Reddish title text
          ),
          content: Scrollbar(
            child: SingleChildScrollView(
              child: Text(
                text,
                style: TextStyle(color: Colors.red), // Reddish content text
              ),
              physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics()),
            ),
          ),
          actions: [
            TextButton(
              child: Text(
                'RES_SEARCH_NOT_FOUND_CLOSE'.tr(),
                style: TextStyle(color: Colors.red), // Reddish button text
              ),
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
