import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class PDFService {
  static List<String> pdfFiles = [
    'resource/daily_care.pdf',
    'resource/dementia_care_zh.pdf',
    'resource/dementia_care.pdf',
    'resource/wound_care.pdf',
    // Add more PDF file paths here
  ];

  static String woundCarePdf = "";
  static String dailyCarePdf = "";
  static String dementiaCarePdf_zh = "";
  static String dementiaCarePdf = "";

  static Future<void> loadPdfs() async {
    woundCarePdf = await fromAsset('assets/resource/daily_care.pdf', 'daily_care.pdf');
    dailyCarePdf = await fromAsset('assets/resource/dementia_care_zh.pdf', 'dementia_care_zh.pdf');
    dementiaCarePdf_zh = await fromAsset('assets/resource/dementia_care.pdf', 'dementia_care.pdf');
    dementiaCarePdf = await fromAsset('assets/resource/wound_care.pdf', 'wound_care.pdf');
  }

  static Future<String> fromAsset(String asset, String filename) async {
    try {
      final ByteData data = await rootBundle.load(asset);
      final Directory directory = await getApplicationDocumentsDirectory();
      final File file = File('${directory.path}/$filename');
      await file.writeAsBytes(data.buffer.asUint8List());
      return file.path;
    } catch (e) {
      throw Exception('Error loading asset $asset: $e');
    }
  }

  static Future<List<int>> readDocumentData(String name) async {
    final ByteData data = await rootBundle.load('assets/$name');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
