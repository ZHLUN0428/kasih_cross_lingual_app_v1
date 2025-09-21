import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

List<Map<String, String>> allSentenceCard = [];
Future<List<Map<String, String>>> buildSentencesCard() async {
  Directory appDocDir = await getApplicationDocumentsDirectory();
  String appDocPath = appDocDir.path;
  String basePath = path.join(appDocPath, 'resource', 'sentences');
  List<String> categories = [
    'care',
    'cloth',
    'education',
    'food',
    'fun',
    'live',
    'other',
    'transportation'
  ];
  allSentenceCard.clear();
  for (String category in categories) {
    Directory categoryDir = Directory(path.join(basePath, category));
    if (await categoryDir.exists()) {
      List<FileSystemEntity> jsonFiles = categoryDir.listSync().where((entity) {
        return entity is File && entity.path.endsWith('.json');
      }).toList();
      for (var jsonFile in jsonFiles) {
        File file = File(jsonFile.path);
        String jsonString = await file.readAsString();
        List<dynamic> Sentences = json.decode(jsonString);
        for (var phrase in Sentences) {
          allSentenceCard.add(Map<String, String>.from(phrase));
        }
      }
    } else {
      print('Category directory does not exist: $categoryDir');
    }
  }
  print(allSentenceCard);
  return allSentenceCard;
}

Future<List<Map<String, String>>> findSentencesCard(String query) async {
  return allSentenceCard.where((map) {
    String lowerQuery = query.toLowerCase();

    return (map["zh"]?.toLowerCase().contains(lowerQuery) ?? false) ||
        (map["id"]?.toLowerCase().contains(lowerQuery) ?? false) ||
        (map["en"]?.toLowerCase().contains(lowerQuery) ?? false) ||
        (map["tai"]?.toLowerCase().contains(lowerQuery) ?? false) ||
        (map["tailo"]?.toLowerCase().contains(lowerQuery) ?? false);
  }).toList();
}
