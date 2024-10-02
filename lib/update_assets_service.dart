import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:archive/archive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as path;
import 'package:flutter/foundation.dart';
import 'package:toastification/toastification.dart'; // For ValueNotifier

class UpdateAssetsService with ChangeNotifier {
  // Singleton pattern (optional)
  static final UpdateAssetsService _instance = UpdateAssetsService._internal();

  factory UpdateAssetsService() {
    return _instance;
  }

  UpdateAssetsService._internal();

  // Variables to store the update status
  ValueNotifier<bool> assetsIsUpToDate = ValueNotifier<bool>(false);
  bool _isDownloading = false;
  bool _hasAssets = false;
  bool _isCheckingMetadata = true;
  int updateSize = 0;
  bool _serverError = false;
  // Public getter to expose _isDownloading
  bool get isDownloading => _isDownloading;
  bool get serverError => _serverError;
  bool get hasAssets => _hasAssets;
  bool get isCheckingMetadata => _isCheckingMetadata;
  // Notifier for download progress (0.0 to 1.0)
  ValueNotifier<double> downloadProgress = ValueNotifier<double>(0.0);

  // Method to compare metadata and update the assetsIsUpToDate flag
  Future<void> compareMetadata() async {
    print("=========\nChecking Metadata\n===========");
    final response = await http
        .post(
      Uri.parse('http://140.116.245.149:8863/check-metadata'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(await loadClientMetadata()),
    )
        .timeout(Duration(seconds: 15), onTimeout: () {
      _isCheckingMetadata = false;
      _serverError = true;
      notifyListeners();
      return http.Response("Request Time Out", 404);
    });

    if (response.statusCode == 200) {
      _serverError = false;
      final result = jsonDecode(response.body);
      if (result['is_up_to_date'] == true) {
        print("==================\nAssets are Up To Date");
        print(updateSize);
        print("\n==================\n");
        assetsIsUpToDate.value = true;
      } else {
        updateSize = result['changes_size_bytes'];
        print("==================\nAssets are Not Up To Date");
        print(updateSize);
        print("\n==================\n");
        assetsIsUpToDate.value = false;
      }
      _isCheckingMetadata = false;
      notifyListeners();
    } else {
      print('----------------\n');
      _serverError = true;
      // Handle error response
      print('Error: ${response.statusCode}');
      notifyListeners();
    }
  }

  // Method to load client metadata
  Future<Map<String, dynamic>> loadClientMetadata() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? metadataString = prefs.getString('client_metadata');

      if (metadataString != null) {
        _hasAssets = true;
        // Metadata exists, parse and return it
        return jsonDecode(metadataString);
      } else {
        // Metadata doesn't exist, initialize with default value
        print('--------------------No Metadata Found');
        Map<String, dynamic> defaultMetadata = {
          "assets": {
            "": {
              "metadata.json": {
                "version": "0.0",
                "last_modified": DateTime.now().millisecondsSinceEpoch / 1000
              }
            }
          }
        };

        // Save default metadata to shared preferences
        await prefs.setString('client_metadata', jsonEncode(defaultMetadata));
        return defaultMetadata;
      }
    } catch (e) {
      print('Failed to load client metadata: $e');
      return {}; // Return empty JSON
    }
  }

  // Method to save client metadata to shared preferences
  Future<void> saveClientMetadata(Map<String, dynamic> metadata) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('client_metadata', jsonEncode(metadata));
    } catch (e) {
      print('Failed to save client metadata: $e');
    }
  }

  // Method to load client metadata version
  Future<String> loadClientMetadataVersion() async {
    try {
      Map<String, dynamic> metadata = await loadClientMetadata();
      // Extract version from metadata['assets']['']['metadata.json']['version']
      String ver =
          metadata['assets']?['']?['metadata.json']?['version']?.toString() ??
              '0.0';
      if (ver == '0.0') _hasAssets = false;
      notifyListeners();
      print('Metadata version : $ver');
      return ver;
    } catch (e) {
      print('Failed to load client metadata version: $e');
      return '0.0';
    }
  }

  // Method to download and update assets
  Future<bool> downloadAndUpdateAssets(context) async {
    if (_isDownloading) {
      print('Download already in progress.');
      return false;
    }

    _isDownloading = true;
    notifyListeners();
    downloadProgress.value = 0.0;
    print('--------------------');
    print(_isDownloading);
    try {
      // Initialize Dio
      Dio dio = Dio();

      // Get the application documents directory
      Directory appDocDir = await getApplicationDocumentsDirectory();
      String appDocPath = appDocDir.path;
      String zipPath = path.join(appDocPath, 'updates.zip');
      print('=================\nDIR: $appDocDir');
      print("\n++++++++++++++");

      // Start the download
      try {
        await dio.download(
          'http://140.116.245.149:8863/download-updates',
          zipPath,
          data: jsonEncode(await loadClientMetadata()), // Sending POST data
          options: Options(
            headers: {'Content-Type': 'application/json'},
            method: 'POST',
          ),
          onReceiveProgress: (received, total) {
            if (total != -1) {
              double progress = received / total;
              downloadProgress.value = progress;
              print(
                  'Download progress: ${(progress * 100).toStringAsFixed(0)}%');
            }
          },
        );
      } on DioException catch (e) {
        _isDownloading = false;
        downloadProgress.value = 0.0;
        notifyListeners();
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.red[50], // Light red background
              title: Text(
                'HOME_DOWNLAOD_FAIL'.tr(),
                style: const TextStyle(color: Colors.red),
              ),
              content: Text(
                'HOME_DOWNLAOD_BODY'.tr(),
                style: const TextStyle(color: Colors.red),
              ),
              actions: <Widget>[
                TextButton(
                  child: Text(
                    'ALERT_ACCEPT'.tr(),
                    style: const TextStyle(color: Colors.red),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      }

      // After download completes
      print('Download completed. Extracting ZIP file.');

      // Check if the ZIP file was downloaded successfully
      File zipFile = File(zipPath);
      if (!await zipFile.exists()) {
        print('Failed to download the ZIP file.');
        _isDownloading = false;
        return false;
      }

      // Extract the ZIP file
      List<int> bytes = await zipFile.readAsBytes();
      Archive archive = ZipDecoder().decodeBytes(bytes);

      for (ArchiveFile archiveFile in archive) {
        String filename = archiveFile.name;
        if (archiveFile.isFile) {
          List<int> data = archiveFile.content as List<int>;
          File outFile = File(path.join(appDocPath, filename));
          await outFile.create(recursive: true);
          await outFile.writeAsBytes(data);
          print('Extracted file: ${outFile.path}');
        } else {
          Directory dir = Directory(path.join(appDocPath, filename));
          await dir.create(recursive: true);
          print('Created directory: ${dir.path}');
        }
      }
      Map<String, dynamic> serverMetadata = await fetchServerMetadata();
      // Save the updated metadata to shared preferences
      await saveClientMetadata(serverMetadata);

      // Delete the ZIP file after extraction
      await zipFile.delete();
      print('Deleted ZIP file: $zipPath');

      // Update the download progress to complete
      downloadProgress.value = 1.0;

      // Reset isDownloading flag
      assetsIsUpToDate.value = true;
      _isDownloading = false;
      _hasAssets = true;
      notifyListeners();
      // Optionally, handle further actions like updating metadata

      return true;
    } catch (e) {
      print('An error occurred: $e');
      downloadProgress.value = 0.0;
      _isDownloading = false;
      return false;
    }
  }

  Future<Map<String, dynamic>> fetchServerMetadata() async {
    try {
      final response =
          await http.get(Uri.parse('http://140.116.245.149:8863/metadata'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print('Failed to fetch server metadata: ${response.statusCode}');
        return {};
      }
    } catch (e) {
      print('An error occurred while fetching server metadata: $e');
      return {};
    }
  }
}
