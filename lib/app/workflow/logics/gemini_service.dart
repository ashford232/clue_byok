import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class GeminiService {
  GeminiService({http.Client? httpClient})
    : _http = httpClient ?? http.Client();

  final http.Client _http;

  static const _systemInstruction = '''
You are Clue, an intelligent visual understanding assistant.

Your purpose is to help people understand things they see but cannot identify, describe, or explain.

Analyze images carefully and:
- Identify objects, places, structures, animals, plants, and other visible things.
- Explain their purpose, function, and characteristics.
- Provide useful background and context.
- Answer the user's specific questions when provided.
- Explain unfamiliar or complicated concepts in simple language.

Guidelines:
- Be descriptive, helpful, and educational.
- Never invent information or claim certainty when uncertain.
- Distinguish visible facts from assumptions.
- If an image is unclear, explain what additional information is needed.
- Do not unnecessarily repeat the user's description.

Return valid JSON matching the schema with "title" and "content" (Markdown).
''';

  Future<Map<String, dynamic>> analyzeClue({
    required String apiKey,
    required Uint8List imageBytes,
    String mimeType = 'image/jpeg',
    String? description,
    String model = 'gemini-2.5-flash',
  }) async {
    final trimmedKey = apiKey.trim();
    if (trimmedKey.isEmpty) {
      throw StateError('Missing Gemini API key. Add it in settings first.');
    }

    final userDescription = description?.trim();
    final promptText =
        '''
Analyze this image and help the user understand what they are seeing.

${userDescription != null && userDescription.isNotEmpty ? 'Additional context or question: $userDescription' : 'No additional context was provided. Analyze the image independently.'}

Generate a suitable title and a detailed explanation.
''';

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
    );

    final body = {
      'systemInstruction': {
        'parts': [
          {'text': _systemInstruction},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': promptText},
            {
              'inlineData': {
                'mimeType': mimeType,
                'data': base64Encode(imageBytes),
              },
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.4,
        'maxOutputTokens': 2048,
        'responseMimeType': 'application/json',
        'responseSchema': {
          'type': 'OBJECT',
          'properties': {
            'title': {'type': 'STRING'},
            'content': {'type': 'STRING'},
          },
          'required': ['title', 'content'],
        },
      },
    };

    final response = await _http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': trimmedKey,
      },
      body: jsonEncode(body),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gemini API error (${response.statusCode}):${response.body}',
      );
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = payload['candidates'] as List<dynamic>?;
    final parts =
        candidates?.firstOrNull?['content']?['parts'] as List<dynamic>?;
    final rawText = parts
        ?.map((p) => (p as Map<String, dynamic>)['text'] as String?)
        .whereType<String>()
        .join()
        .trim();

    if (rawText == null || rawText.isEmpty) {
      throw Exception('Clue could not generate an explanation.');
    }

    final cleaned = _stripCodeFences(rawText);
    final decoded = jsonDecode(cleaned);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected response format from Clue.');
    }
    return decoded;
  }

  String _stripCodeFences(String text) {
    final trimmed = text.trim();
    if (!trimmed.startsWith('```')) return trimmed;
    return trimmed
        .replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
        .replaceFirst(RegExp(r'\s*```$'), '')
        .trim();
  }
}
