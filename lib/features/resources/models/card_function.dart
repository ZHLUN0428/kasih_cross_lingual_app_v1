import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

Map<String, List<Map<String, String>>> allCardsByType = {};
// type: 'phrases', 'sentences'
Future<List<Map<String, String>>> buildPhrasesCard(String type) async {
  Directory appDocDir = await getApplicationDocumentsDirectory();
  String appDocPath = appDocDir.path;
  String basePath = path.join(appDocPath, 'resource', type);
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
  allCardsByType.putIfAbsent(type, () => <Map<String, String>>[]);
  final allCards = allCardsByType[type]!;
  allCards.clear();
  for (String category in categories) {
    Directory categoryDir = Directory(path.join(basePath, category));
    if (await categoryDir.exists()) {
      List<FileSystemEntity> jsonFiles = categoryDir.listSync().where((entity) {
        return entity is File && entity.path.endsWith('.json');
      }).toList();
      for (var jsonFile in jsonFiles) {
        File file = File(jsonFile.path);
        String jsonString = await file.readAsString();
        List<dynamic> phrases = json.decode(jsonString);
        for (var phrase in phrases) {
          allCards.add(Map<String, String>.from(phrase));
        }
      }
    } else {
      print('Category directory does not exist: $categoryDir');
    }
  }
  print(allCards);
  return allCards;
}

Future<List<Map<String, String>>> findPhrasesCard(String type, String query) async {
  return allCardsByType[type]?.where((map) {
    String lowerQuery = query.toLowerCase();

    return (map["zh"]?.toLowerCase().contains(lowerQuery) ?? false) ||
        (map["id"]?.toLowerCase().contains(lowerQuery) ?? false) ||
        (map["en"]?.toLowerCase().contains(lowerQuery) ?? false) ||
        (map["tai"]?.toLowerCase().contains(lowerQuery) ?? false) ||
        (map["tailo"]?.toLowerCase().contains(lowerQuery) ?? false) ||
        (map["hakka"]?.toLowerCase().contains(lowerQuery) ?? false) ||
        (map["hakka_pinyin"]?.toLowerCase().contains(lowerQuery) ?? false);
  }).toList() ?? [];
}
