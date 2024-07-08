import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:kasih_cross_lingual_app/resourcePage/caringTipsPage/book_selection.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controls/control_page_and_auth.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key, required this.currentPage}) : super(key: key);

  final IndexControl currentPage;
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool isMicPressed = false;
  bool isLoading = false;
  String? selectedPdfPath;
  int? selectedPageIndex;
  int? currentPage = 0;
  int? totalPage;
  String woundCarePdf = "";
  String dailyCarePdf = "";
  String dementiaCarePdf_zh = "";
  String dementiaCarePdf = "";
  List<String> pdfFiles = [
    'resource/daily_care.pdf',
    'resource/dementia_care_zh.pdf',
    'resource/dementia_care.pdf',
    'resource/wound_care.pdf',
    // Add more PDF file paths here
  ];
  List<Map<String, String>> searchResults = [];

  @override
  void initState() {
    super.initState();
    fromAsset('assets/resource/daily_care.pdf', 'daily_care.pdf').then((f) {
      setState(() {
        woundCarePdf = f.path;
      });
    });
    fromAsset('assets/resource/dementia_care_zh.pdf', 'dementia_care_zh.pdf').then((f) {
      setState(() {
        dementiaCarePdf_zh = f.path;
      });
    });
    fromAsset('assets/resource/dementia_care.pdf', 'dementia_care.pdf').then((f) {
      setState(() {
        dementiaCarePdf = f.path;
      });
    });
    fromAsset('assets/resource/wound_care.pdf', 'wound_care.pdf').then((f) {
      setState(() {
        dailyCarePdf = f.path;
      });
    });
  }

  Future<File> fromAsset(String asset, String filename) async {
    try {
      final ByteData data = await rootBundle.load(asset);
      final Directory directory = await getApplicationDocumentsDirectory();
      final File file = File('${directory.path}/$filename');
      await file.writeAsBytes(data.buffer.asUint8List());
      return file;
    } catch (e) {
      throw Exception('Error loading asset $asset: $e');
    }
  }

  void _toggleMicColor() {
    setState(() {
      isMicPressed = !isMicPressed;
    });
  }

  Future<void> _searchInPdfs() async {
    final String searchText = searchController.text;
    if (searchText.isEmpty) {
      _showResult('Please enter text to search.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    bool textFound = false;
    searchResults.clear();

    for (String pdfFile in pdfFiles) {
      PdfDocument document = PdfDocument(inputBytes: await _readDocumentData(pdfFile));
      PdfTextExtractor extractor = PdfTextExtractor(document);
      List<MatchedItem> findResult = extractor.findText([searchText]);
      List<List<dynamic>> data = [
        [
          "RES_CARE_SKILLS".tr(),
          "assets/backgrounds/general_caring.png",
          () {
            setState(() {
              selectedPdfPath = woundCarePdf;
            });
          }
        ],
        [
          "RES_CARE_DEMENPATIENTS".tr(),
          "assets/backgrounds/taking_care.png",
          () {
            setState(() {
              selectedPdfPath = dementiaCarePdf_zh;
            });
          }
        ],
        [
          "HOME_WOUND_CARE_TXT".tr(),
          "assets/backgrounds/wound_care.jpg",
          () {
            setState(() {
              selectedPdfPath = dailyCarePdf;
            });
          }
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
      _showResult('The text is not found in any of the documents.');
    } else {
      setState(() {});
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<List<int>> _readDocumentData(String name) async {
    final ByteData data = await rootBundle.load('assets/$name');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  void _showResult(String text) {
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

  Widget _buildResultList() {
    return ListView.builder(
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final result = searchResults[index];
        return Column(
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  selectedPdfPath = result['path'];
                  selectedPageIndex = int.tryParse(result['pageIndex'] ?? '0');
                });
              },
              child: Stack(
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 16.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 1,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.0),
                      child: ColorFiltered(
                        colorFilter: const ColorFilter.mode(
                          Color.fromRGBO(206, 59, 59, 0.3),
                          BlendMode.srcOver,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(result['image']!),
                              fit: BoxFit.cover,
                            ),
                          ),
                          height: MediaQuery.of(context).size.height * 0.15,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Center(
                      child: Text(
                        result['title']!,
                        style: TextStyle(
                          fontSize: 24 / MediaQuery.of(context).textScaleFactor,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPdfViewer() {
    return Stack(
      children: [
        PDFView(
          filePath: selectedPdfPath,
          enableSwipe: true,
          swipeHorizontal: true,
          autoSpacing: false,
          pageFling: true,
          defaultPage: selectedPageIndex ?? 0,
          onRender: (pages) {
            setState(() {
              totalPage = pages;
            });
          },
          onError: (error) {
            print(error.toString());
          },
          onPageError: (page, error) {
            print('$page: ${error.toString()}');
          },
          onPageChanged: (page, total) {
            setState(() {
              currentPage = page;
              totalPage = total;
            });
          },
        ),
        Positioned(
          bottom: MediaQuery.of(context).size.height * 0.03,
          left: 0,
          right: 0,
          child: Center(
            child: Text(
              "${currentPage! + 1} / $totalPage",
              style: TextStyle(
                fontSize: 24 / MediaQuery.of(context).textScaleFactor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Row(
        children: [
          if (selectedPdfPath == null) ...[
            Expanded(
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(20.0),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: TextField(
                    controller: searchController,
                    focusNode: _focusNode,
                    decoration: InputDecoration(
                      hintText: 'RES_SEARCH_SEARCH'.tr(),
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 10.0),
                    ),
                    style: TextStyle(color: Colors.black),
                    onSubmitted: (value) => _searchInPdfs(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(Icons.mic, color: isMicPressed ? Colors.red : Colors.grey[600]),
                onPressed: _toggleMicColor,
              ),
            ),
          ],
        ],
      ),
      backgroundColor: Colors.red,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          if (selectedPdfPath != null) {
            setState(() {
              selectedPdfPath = null;
              selectedPageIndex = null;
            });
          } else {
            Navigator.pop(context);
          }
        },
      ),
    ),
    body: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          if (isLoading)
            Expanded(
              child: const Center(
                child: const CircularProgressIndicator(),
              ),
            )
          else
            Expanded(
              child: selectedPdfPath == null ? _buildResultList() : _buildPdfViewer(),
            ),
        ],
      ),
    ),
  );
}

}
