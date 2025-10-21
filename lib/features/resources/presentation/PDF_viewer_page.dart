import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:kasih_cross_lingual_app/features/resources/presentation/send_analytics_function.dart';
import 'package:path_provider/path_provider.dart';
import 'package:kasih_cross_lingual_app/app/appBar.dart';  // For Kasih App Bar
import 'package:easy_localization/easy_localization.dart';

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
    final path = widget.pdfAssetPath;
    final parts = path.split('/');

    if (path.contains('daily')) {
      sendAnalytic('PDF', 'pdf_Name', 'Daily Care');
    } else if (path.contains('dementia')) {
      sendAnalytic('PDF', 'pdf_Name', 'Dementia Care');
    } else if (path.contains('wound')) {
      sendAnalytic('PDF', 'pdf_Name', 'Wound Care');
    }

    fromAsset(path, parts.isNotEmpty ? parts.last : 'doc.pdf').then((f) {
      if (!mounted) return;
      setState(() => pdfAssetPath = f.path);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (pdfAssetPath.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    // Simple inline viewer (no UI chrome), same behavior as before
    return PdfViewPinch(
      controller: PdfControllerPinch(
        document: PdfDocument.openFile(pdfAssetPath),
      ),
    );
  }
}

class PDFScreen extends StatefulWidget {
  final String? path;
  const PDFScreen({super.key, this.path});

  @override
  _PDFScreenState createState() => _PDFScreenState();
}

class _PDFScreenState extends State<PDFScreen> with WidgetsBindingObserver {
  late final PdfControllerPinch _controller;

  int _pagesCount = 0;     // total pages
  int _currentPage = 1;    // pdfx pages are 1-based
  bool _isReady = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _controller = PdfControllerPinch(
      document: PdfDocument.openFile(widget.path ?? ''),
      initialPage: 1,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contextHeight = MediaQuery.of(context).size.height;
    final textScale = MediaQuery.of(context).textScaler.scale(1);

    return Scaffold(
      appBar: buildAppBar(context, subtitle: "RES_DECREE_TXT".tr()),
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          PdfViewPinch(
            controller: _controller,
            onDocumentLoaded: (doc) {
              setState(() {
                _pagesCount = doc.pagesCount;
                _isReady = true;
              });
            },
            onPageChanged: (page) {
              setState(() => _currentPage = page);
            },
            builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
              options: const DefaultBuilderOptions(),
              documentLoaderBuilder: (_) =>
                  const Center(child: CircularProgressIndicator()),
              pageLoaderBuilder: (_) =>
                  const Center(child: CircularProgressIndicator()),
              errorBuilder: (_, error) {
                setState(() => _errorMessage = error.toString());
                return Center(child: Text(_errorMessage));
              },
            ),
          ),

          if (_errorMessage.isNotEmpty)
            Center(child: Text(_errorMessage)),

          if (!_isReady && _errorMessage.isEmpty)
            const Center(child: CircularProgressIndicator()),

          // page numbers overlay
          if (_isReady && _errorMessage.isEmpty)
            Positioned(
              bottom: contextHeight * 0.03,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  '$_currentPage / $_pagesCount',
                  style: TextStyle(
                    fontSize: 24 / textScale,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<File> fromAsset(String asset, String filename) async {
  // Copy PDF from assets to a readable local file (unchanged)
  final completer = Completer<File>();
  try {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$filename');
    final data = await rootBundle.load(asset);
    final bytes = data.buffer.asUint8List();
    await file.writeAsBytes(bytes, flush: true);
    completer.complete(file);
  } catch (e) {
    throw Exception('Error parsing asset file!');
  }
  return completer.future;
}
