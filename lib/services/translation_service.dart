import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class TranslationService {
  static const String _endpoint = 'https://api.mymemory.translated.net/get';
  final http.Client _client;

  TranslationService({http.Client? client}) : _client = client ?? http.Client();

  Future<String?> translateEnToPtBr(String text) async {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) return null;

    // Respeita o limite de tamanho por requisição da API gratuita.
    final String safeText =
        trimmed.length > 480 ? trimmed.substring(0, 480) : trimmed;

    try {
      final Uri uri = Uri.parse(_endpoint).replace(
        queryParameters: <String, String>{
          'q': safeText,
          'langpair': 'en|pt-BR',
        },
      );

      final http.Response response =
          await _client.get(uri).timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) return null;

      final Object? rawDecoded = jsonDecode(response.body);
      if (rawDecoded is! Map<String, dynamic>) return null;

      final Object? rawData = rawDecoded['responseData'];
      if (rawData is! Map<String, dynamic>) return null;

      final String? translated = rawData['translatedText'] as String?;
      if (translated == null || translated.trim().isEmpty) return null;

      return translated.trim();
    } on TimeoutException {
      return null;
    } catch (_) {
      return null;
    }
  }
}