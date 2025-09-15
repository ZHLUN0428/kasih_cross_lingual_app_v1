// lib/core/api/api_gateway_service.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class ApiGatewayService {
  ApiGatewayService({this.baseUrl = 'http://140.116.245.157:57788'});

  final String baseUrl;

  /// 語音辨識：回傳文字
  Future<String> speechToText({
    required Uint8List wavBytes,
    required String originLang, // e.g. 'tai'
  }) async {
    final url = Uri.parse('$baseUrl/speech2text');
    final body = jsonEncode({
      'audio': base64Encode(wavBytes),
      'origin_lang': originLang,
    });
    final resp = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      return (data['transcription'] ?? '').toString();
    } else {
      throw Exception('speech2text error: ${resp.statusCode} ${resp.body}');
    }
  }

  /// 翻譯：回傳翻譯文字
  Future<String> translate({
    required String text,
    required String originLang,
    required String targetLang,
  }) async {
    final url = Uri.parse('$baseUrl/translate');
    final body = jsonEncode({
      'text': text,
      'origin_lang': originLang,
      'target_lang': targetLang,
    });
    final resp = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      return (data['translation'] ?? '').toString();
    } else {
      throw Exception('translate error: ${resp.statusCode} ${resp.body}');
    }
  }

  /// 語音合成：回傳音檔 bytes（wav）
  Future<Uint8List> textToSpeech({
    required String text,
    required String language, // e.g. 'tai'
  }) async {
    final url = Uri.parse('$baseUrl/text2speech');
    final body = jsonEncode({
      'text': text,
      'language': language,
    });
    final resp = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      final audioB64 = (data['audio'] ?? '').toString();
      if (audioB64.isEmpty) {
        throw Exception('text2speech: empty audio data');
      }
      return base64Decode(audioB64);
    } else {
      throw Exception('text2speech error: ${resp.statusCode} ${resp.body}');
    }
  }
}
