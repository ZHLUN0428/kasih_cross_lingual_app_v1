import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:kasih_cross_lingual_app/controls/control_page_and_auth.dart';
import 'package:kasih_cross_lingual_app/functions/play_language_voice.dart';
import 'package:kasih_cross_lingual_app/main.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/phrasesPage/cards/phrases.dart';
import 'package:kasih_cross_lingual_app/resourcePage/liveLearningPage/sentencePage/cards/sentences.dart';

class SearchResults {
  static Widget buildResultList(
      BuildContext context,
      List<Map<String, dynamic>> items,
      Function(String, int, List<dynamic>) onTapSearchResult, // For PDFs
      IndexControl currentPage,
      AudioPlayerService audioPlayerService,
      bool isListDisabled) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final result = items[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
          child: InkWell(
            onTap: isListDisabled
                ? null // Disable onTap when the list is disabled
                : () {
                    if (result['isPdf'] == true) {
                      onTapSearchResult(
                        result['pdfFile']!,
                        int.tryParse(result['pageIndex'] ?? '0')!,
                        result['pages'],
                      );
                    } else if (result['isPhrases'] == true) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => _buildPhrases(
                              currentPage, audioPlayerService, result['item']),
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => _buildSentences(
                              currentPage, audioPlayerService, result['item']),
                        ),
                      );
                    }
                  },
            child: Stack(
              children: [
                Container(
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
                      colorFilter: ColorFilter.mode(
                        isListDisabled
                            ? Colors.grey
                                .withOpacity(0.5) // Grey out when disabled
                            : const Color.fromRGBO(206, 59, 59, 0.3),
                        BlendMode.srcOver,
                      ),
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.15,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage(result['image']!),
                            fit: BoxFit.cover,
                          ),
                        ),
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
                        color: isListDisabled
                            ? Colors.grey // Grey text when disabled
                            : Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _buildPhrases(IndexControl currentPage,
      AudioPlayerService audioPlayerService, List<Map<String, String>> items) {
    List<String> names = items.map((item) => item['zh'] ?? '').toList();
    return Phrases(
      currentPage: currentPage,
      audioPlayerService: audioPlayerService,
      category: '',
      name: names,
      search: true,
    );
  }

  static Widget _buildSentences(
    IndexControl currentPage,
    AudioPlayerService audioPlayerService,
    List<Map<String, String>> items,
  ) {
    List<String> names = items.map((item) => item['zh'] ?? '').toList();
    return Sentences(
      currentPage: currentPage,
      audioPlayerService: audioPlayerService,
      category: '',
      name: names,
      search: true,
    );
  }

  static Widget buildSearchHistory(
      BuildContext context,
      List<String> searchHistory,
      Function(String) onTap,
      Function(String) onDelete,
      bool isDisabled) {
    return ListView.builder(
      itemCount: searchHistory.length,
      itemBuilder: (context, index) {
        final query = searchHistory[index];
        return GestureDetector(
          onTap: isDisabled
              ? null // Disable onTap if isDisabled is true
              : () {
                  onTap(query);
                },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5.0),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Icon(
                    Icons.history,
                    color: isDisabled
                        ? Colors.grey[400]
                        : Colors.grey, // Grey out the icon if disabled
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 37.0),
                    child: Text(
                      query,
                      style: TextStyle(
                        color: isDisabled
                            ? Colors.grey[400]
                            : Colors.black, // Grey out the text if disabled
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0.0),
                  child: IconButton(
                    icon: Icon(
                      Icons.close,
                      color: isDisabled
                          ? Colors.grey[400]
                          : Colors.grey, // Grey out the close icon if disabled
                    ),
                    onPressed: isDisabled
                        ? null // Disable delete button if isDisabled is true
                        : () {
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
  final NavigationBar bottomAppBar;
  final IndexControl appCurrentPage;
  const PdfViewerPage(
      {Key? key,
      this.path,
      this.totalPage,
      required this.pagesWithHighlight,
      required this.bottomAppBar,
      required this.appCurrentPage})
      : super(key: key);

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
    if (widget.path!.contains('daily')) {
      sendAnalytic('PDF', 'pdf_Name', 'Daily Care');
    } else if (widget.path!.contains('dementia')) {
      sendAnalytic('PDF', 'pdf_Name', 'Dementia Care');
    } else if (widget.path!.contains('wound')) {
      sendAnalytic('PDF', 'pdf_Name', 'Wound Care');
    }
  }

  // Function to navigate to the previous page
  void _goToPreviousPage() {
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
    final double contextHeight = MediaQuery.of(context).size.height;
    final double appbarHeight = contextHeight * 0.08;
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context);
        return false;
      },
      child: Scaffold(
        bottomNavigationBar: NavigationBar(
          onDestinationSelected: (int index) {
            //Prop is manually passed in because Pdfviewer bottomAppBar need to pop 2x
            //Pop twice to pop from pdfViewer then pop from Search page
            if (mounted) {
              setState(() {
                widget.appCurrentPage.setPage(index);
              });
            }
            Navigator.of(context).pop();
            if (mounted) {
              Navigator.of(context).pop();
            }
          },
          height: widget.bottomAppBar.height,
          indicatorColor: widget.bottomAppBar.indicatorColor,
          selectedIndex: widget.bottomAppBar.selectedIndex,
          destinations: widget.bottomAppBar.destinations,
        ),
        appBar: AppBar(
          toolbarHeight: appbarHeight,
          backgroundColor: Colors.red,
          automaticallyImplyLeading: false,
          flexibleSpace: Container(
            margin: EdgeInsets.only(top: contextHeight * 0.02),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    alignment: Alignment.centerLeft,
                    margin: const EdgeInsets.only(left: 10),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_sharp,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ),
                Container(
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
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
                        color: Colors.white,
                        icon: const Icon(Icons.navigate_before_rounded),
                        onPressed: _goToPreviousPage,
                      ),
                      IconButton(
                        iconSize: 35,
                        color: Colors.white,
                        icon: const Icon(Icons.navigate_next_rounded),
                        onPressed: _goToNextPage,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10), // Spacer for alignment
              ],
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Transform.translate(
                    offset: const Offset(0, -0),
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
                    bottom: MediaQuery.of(context).size.height * 0.03,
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
