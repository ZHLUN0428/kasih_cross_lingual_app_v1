import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
// import 'package:kasih_cross_lingual_app/functions/server_timeout_dialog.dart';
import 'package:kasih_cross_lingual_app/core/update/update_assets_service.dart';
import 'package:provider/provider.dart';
import 'dart:math';

class DownloadPage extends StatefulWidget {
  const DownloadPage({super.key});

  @override
  State<DownloadPage> createState() => _DownloadPageState();
}

class _DownloadPageState extends State<DownloadPage> {
  final List<String> imagePaths = [
    'assets/resource/downloadPage/1.jpg',
    'assets/resource/downloadPage/2.jpg',
    'assets/resource/downloadPage/3.jpg',
    'assets/resource/downloadPage/4.jpg',
    'assets/resource/downloadPage/5.jpg',
    'assets/resource/downloadPage/6.jpg',
    'assets/resource/downloadPage/7.jpg',
    'assets/resource/downloadPage/8.jpg',
    'assets/resource/downloadPage/9.jpg',
    'assets/resource/downloadPage/10.jpg',
    'assets/resource/downloadPage/11.jpg',
    'assets/resource/downloadPage/12.jpg',
    // Add more images as needed
  ];
  final List<String> downloadingSentences = [
    'HOME_DOWNLOAD_ASSETS_DOWNLOADING_MESSAGE1'.tr(),
    'HOME_DOWNLOAD_ASSETS_DOWNLOADING_MESSAGE2'.tr(),
    'HOME_DOWNLOAD_ASSETS_DOWNLOADING_MESSAGE3'.tr(),
    'HOME_DOWNLOAD_ASSETS_DOWNLOADING_MESSAGE4'.tr(),
  ];

  @override
  Widget build(BuildContext context) {
    final updateAssetsService =
        Provider.of<UpdateAssetsService>(context, listen: true);
    String randomDownloadingSentence =
        downloadingSentences[Random().nextInt(downloadingSentences.length)];
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double appbarHeight = contextHeight * 0.08;
    String formatBytes(int bytes) {
      const int kilo = 1024;
      const int mega = kilo * 1024;
      const int giga = mega * 1024;

      if (bytes >= giga) {
        return '${(bytes / giga).toStringAsFixed(2)} GB';
      } else if (bytes >= mega) {
        return '${(bytes / mega).toStringAsFixed(2)} MB';
      } else if (bytes >= kilo) {
        return '${(bytes / kilo).toStringAsFixed(2)} KB';
      } else {
        return '$bytes Bytes';
      }
    }

    String bodyMessage =
        '${"HOME_DOWNLOAD_ASSETS_BODY1".tr()}${formatBytes(updateAssetsService.updateSize)})\n${"HOME_DOWNLOAD_ASSETS_BODY2".tr()}';

    if ((!updateAssetsService.isDownloading &&
            updateAssetsService.assetsIsUpToDate.value) ||
        updateAssetsService.serverError) {
      print(updateAssetsService.isDownloading);
      print(updateAssetsService.assetsIsUpToDate.value);
      print(updateAssetsService.serverError);
      Navigator.of(context).pop(true);
      if (updateAssetsService.serverError) {
        Future.delayed(Duration.zero, () {
          // ServerTimeoutDialog.showTimeoutDialog(context, 'download');
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Server Timeout while fetching download")),
            );
          }
        });
      }
    }

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: appbarHeight,
        backgroundColor: Colors.red,
      ),
      resizeToAvoidBottomInset: true,
      body: updateAssetsService.isCheckingMetadata
          ? const Center(
              child: SpinKitWanderingCubes(
                color: Colors.redAccent,
                size: 50.0,
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: contextHeight * 0.017),
                  CarouselSlider(
                    options: CarouselOptions(
                      autoPlay: true,
                      height: contextHeight * 0.45,
                      enlargeCenterPage: true,
                      viewportFraction: 0.8,
                      autoPlayInterval: const Duration(seconds: 2),
                      autoPlayAnimationDuration:
                          const Duration(milliseconds: 800),
                    ),
                    items: imagePaths.map((imagePath) {
                      return Builder(
                        builder: (BuildContext context) {
                          return Image.asset(
                            imagePath,
                            fit: BoxFit.contain,
                            width: double.infinity,
                          );
                        },
                      );
                    }).toList(),
                  ),
                  SizedBox(height: contextHeight * 0.017),
                  updateAssetsService.isDownloading
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: contextHeight * 0.04),
                              SizedBox(
                                width: contextWidth * 0.85,
                                child: ValueListenableBuilder<double>(
                                  valueListenable:
                                      updateAssetsService.downloadProgress,
                                  builder: (context, value, child) {
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(12.0),
                                      child: LinearProgressIndicator(
                                        value: value,
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                                Colors.green),
                                        minHeight: 12.0,
                                        backgroundColor: Colors.grey[300],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              SizedBox(height: contextHeight * 0.017),
                              ValueListenableBuilder<double>(
                                valueListenable:
                                    updateAssetsService.downloadProgress,
                                builder: (context, value, child) {
                                  return Text(
                                    '${(value * 100).toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                      fontSize: 28.0,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Text(
                            bodyMessage,
                            style: const TextStyle(fontSize: 18.0),
                          ),
                        ),

                  // Spacer(),
                  SizedBox(height: contextHeight * 0.005),
                  // Buttons Section
                  updateAssetsService.isDownloading
                      ? Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            randomDownloadingSentence,
                            style: const TextStyle(fontSize: 22.0),
                          ),
                        )
                      : Column(
                          children: [
                            SizedBox(height: contextHeight * 0.03),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Material(
                                  borderRadius: BorderRadius.circular(8.0),
                                  elevation: 6.0,
                                  shadowColor: Colors.black,
                                  child: Container(
                                    width: 150,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[400],
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    child: TextButton(
                                      onPressed: () {
                                        Navigator.of(context).pop(false);
                                      },
                                      child: Text(
                                        'HOME_DOWNLOAD_ASSETS_CANCEL'.tr(),
                                        style: const TextStyle(
                                          color: Colors.black87,
                                          fontSize: 20.0,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Material(
                                  borderRadius: BorderRadius.circular(8.0),
                                  elevation: 6.0,
                                  shadowColor: Colors.black,
                                  child: Container(
                                    width: 150,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    child: TextButton(
                                      onPressed: () {
                                        updateAssetsService
                                            .downloadAndUpdateAssets(context);
                                      },
                                      child: Text(
                                        'HOME_DOWNLOAD_ASSETS_DOWNLOAD'.tr(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20.0,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                ],
              ),
            ),
    );
  }
}
