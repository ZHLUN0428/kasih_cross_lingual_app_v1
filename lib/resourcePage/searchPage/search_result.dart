import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

class SearchResults {
  //Build result card as in caringTipsPage
  static Widget buildResultList(BuildContext context,
      List<Map<String, dynamic>> searchResults, Function(String, int) onTap) {
    return ListView.builder(
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final result = searchResults[index];
        return Column(
          children: [
            InkWell(
              onTap: () {
                onTap(result['pdfFile']!,
                    int.tryParse(result['pageIndex'] ?? '0')!);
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

  //Custom PDF Viewer
  static Widget buildPdfViewer(BuildContext context, String path, int pageIndex,
      Function(int, int) onPageChanged, int currentPage, int totalPage) {
    return Stack(
      children: [
        PDFView(
          filePath: path,
          enableSwipe: true,
          swipeHorizontal: true,
          autoSpacing: false,
          pageFling: true,
          defaultPage: pageIndex,
          onRender: (pages) {
            onPageChanged(currentPage, pages!);
          },
          onError: (error) {
            print(error.toString());
          },
          onPageError: (page, error) {
            print('$page: ${error.toString()}');
          },
          onPageChanged: (page, total) {
            onPageChanged(page!, total!);
          },
        ),
        Positioned(
          bottom: MediaQuery.of(context).size.height * 0.03,
          left: 0,
          right: 0,
          child: Center(
            child: Text(
              "${currentPage + 1} / $totalPage",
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
