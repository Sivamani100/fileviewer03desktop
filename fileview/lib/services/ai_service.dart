import 'dart:convert';
import 'package:http/http.dart' as http;

class AiService {
  static const String _apiKey =
      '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';
  static const String _baseUrl =
      'https://integrate.api.nvidia.com/v1/chat/completions';
  static const String _model = 'google/gemma-4-31b-it';

  /// Sends [userMessage] along with optional [pdfContext] to the NVIDIA AI API.
  /// Returns the AI's response as a plain string.
  static Future<String> getResponse(
      String userMessage, List<String> pdfPaths) async {
    // Build a system context string from attached PDF file names
    String systemPrompt =
        'You are PureAI, a helpful AI assistant embedded inside a PDF reader app. '
        'You help users understand, summarize, and analyze their PDF documents. '
        'Answer clearly and concisely. Use markdown-style formatting when helpful.';

    if (pdfPaths.isNotEmpty) {
      final fileNames = pdfPaths.map((p) => p.split('/').last).join(', ');
      systemPrompt +=
          '\n\nThe user has attached the following PDF(s): $fileNames. '
          'Refer to them when answering questions about their content.';
    }

    final body = jsonEncode({
      'model': _model,
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': userMessage},
      ],
      'max_tokens': 2048,
      'temperature': 0.7,
      'top_p': 0.95,
      'stream': false,
    });

    try {
      final response = await http
          .post(
            Uri.parse(_baseUrl),
            headers: {
              'Authorization': 'Bearer $_apiKey',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: body,
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] as String? ??
            'No response from AI.';
      } else {
        final err = jsonDecode(response.body);
        return '⚠️ API Error ${response.statusCode}: ${err['message'] ?? response.body}';
      }
    } catch (e) {
      return '⚠️ Connection failed: $e';
    }
  }
}
