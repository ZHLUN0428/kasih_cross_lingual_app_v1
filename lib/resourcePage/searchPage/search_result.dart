import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

class SearchResults {
  //Build result card as in caringTipsPage
  static Widget buildResultList(
      BuildContext context,
      List<Map<String, dynamic>> searchResults,
      Function(String, int, List<dynamic>) onTap) {
    return ListView.builder(
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final result = searchResults[index];
        return Column(
          children: [
            InkWell(
              onTap: () {
                onTap(result['pdfFile']!,
                    int.tryParse(result['pageIndex'] ?? '0')!, result['pages']);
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

  static Widget buildSearchHistory(
      BuildContext context,
      List<String> searchHistory,
      Function(String) onTap,
      Function(String) onDelete) {
    print(searchHistory);
    return ListView.builder(
      itemCount: searchHistory.length,
      itemBuilder: (context, index) {
        final query = searchHistory[index];
        return GestureDetector(
          onTap: () {
            onTap(query);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5.0),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Icon(Icons.history, color: Colors.grey),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 37.0),
                    child: Text(query),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0.0),
                  child: IconButton(
                    icon: Icon(Icons.close, color: Colors.grey),
                    onPressed: () {
                      onDelete(query);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class PdfViewerPage extends StatefulWidget {
  final String? path;
  final int? totalPage;
  final List<dynamic> pagesWithHighlight;

  const PdfViewerPage({
    Key? key,
    this.path,
    this.totalPage,
    required this.pagesWithHighlight,
  }) : super(key: key);

  @override
  _PdfViewerPageState createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  int currentPage = 0;
  int? totalPages = 0;
  PDFViewController? _pdfViewController;
  int index = 0;
  @override
  void initState() {
    super.initState();
    currentPage = (widget.pagesWithHighlight.isNotEmpty)
        ? widget.pagesWithHighlight[index] - 1
        : 0;
    totalPages = widget.totalPage;
  }

  // Function to navigate to the previous page
  void _goToPreviousPage() {
    print(widget.pagesWithHighlight);
    setState(() {
      index = (index > 0) ? index - 1 : widget.pagesWithHighlight.length - 1;
      currentPage = widget.pagesWithHighlight[index] - 1;
    });
    _pdfViewController?.setPage(currentPage);
  }

  // Function to navigate to the next page
  void _goToNextPage() {
    if (widget.pagesWithHighlight.isNotEmpty) {
      setState(() {
        index = (index < widget.pagesWithHighlight.length - 1) ? index + 1 : 0;
        currentPage = widget.pagesWithHighlight[index] - 1;
      });
      _pdfViewController?.setPage(currentPage);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.red,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                "${index + 1} / ${widget.pagesWithHighlight.length}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                iconSize: 35,
                color: Colors.black,
                icon: Icon(Icons.navigate_before_rounded),
                onPressed: _goToPreviousPage,
              ),
              IconButton(
                iconSize: 35,
                color: Colors.black,
                icon: Icon(Icons.navigate_next_rounded),
                onPressed: _goToNextPage,
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Transform.translate(
                    offset: const Offset(0, -40),
                    child: PDFView(
                      filePath: widget.path,
                      enableSwipe: true,
                      swipeHorizontal: true,
                      autoSpacing: false,
                      pageFling: true,
                      defaultPage: currentPage,
                      onRender: (pages) {
                        setState(() {
                          totalPages = pages!;
                        });
                      },
                      onViewCreated: (PDFViewController pdfViewController) {
                        _pdfViewController = pdfViewController;
                      },
                      onError: (error) {
                        print(error.toString());
                      },
                      onPageError: (page, error) {
                        print('$page: ${error.toString()}');
                      },
                      onPageChanged: (page, total) {
                        setState(() {
                          currentPage = page!;
                          totalPages = total!;
                        });
                      },
                    ),
                  ),
                  Positioned(
                    bottom: MediaQuery.of(context).size.height * 0.1,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Text(
                        "${currentPage + 1} / $totalPages",
                        style: TextStyle(
                          fontSize: 24 / MediaQuery.of(context).textScaleFactor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
