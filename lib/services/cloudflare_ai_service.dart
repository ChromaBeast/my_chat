import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'dart:developer' as developer;

/// Cloudflare Workers AI Service for chat completions
/// Uses @cf/meta/llama-3.2-1b-instruct - smallest/fastest model for cost efficiency
class CloudflareAIService extends GetxService {
  final String accountId = dotenv.env['CLOUDFLARE_ACCOUNT_ID'] ?? '';
  final String apiToken = dotenv.env['CLOUDFLARE_API_TOKEN'] ?? '';

  // Cost-effective model: smallest Llama model
  static const String _model = '@cf/meta/llama-3.2-1b-instruct';

  final RxList<Map<String, String>> conversationHistory =
      <Map<String, String>>[].obs;

  String get _baseUrl =>
      'https://api.cloudflare.com/client/v4/accounts/$accountId/ai/run/$_model';

  String _cleanResponse(String text) {
    // Process markdown formatting
    final regexBold = RegExp(r'\*\*(.*?)\*\*', dotAll: true);
    text = text.replaceAllMapped(regexBold, (match) {
      return '<<bold>>${match.group(1)}<</bold>>';
    });

    // Replace common emoji patterns
    final cleanText = text
        .replaceAll('ð', '😊')
        .replaceAll(':)', '😊')
        .replaceAll(':-)', '😊')
        .replaceAll(':D', '😃')
        .replaceAll(':-D', '😃')
        .replaceAll(';)', '😉')
        .replaceAll(';-)', '😉')
        .replaceAll(':P', '😛')
        .replaceAll(':-P', '😛')
        .replaceAll(':p', '😛');

    return cleanText;
  }

  Stream<String> getChatCompletion(List<Map<String, String>> messages) async* {
    try {
      final client = http.Client();
      final request = http.Request('POST', Uri.parse(_baseUrl))
        ..headers['Content-Type'] = 'application/json'
        ..headers['Authorization'] = 'Bearer $apiToken'
        ..headers['Accept'] = 'text/event-stream'
        ..body = jsonEncode({
          'messages': messages,
          'max_tokens': 800,
          'stream': true,
        });

      final response = await client.send(request);

      if (response.statusCode == 200) {
        String fullResponse = '';
        await for (var chunk in response.stream.transform(utf8.decoder)) {
          final lines = chunk.split('\n');
          for (var line in lines) {
            if (line.startsWith('data: ')) {
              final data = line.substring(6).trim();
              if (data == '[DONE]') {
                break;
              }
              try {
                final Map<String, dynamic> parsedData = jsonDecode(data);
                // Cloudflare Workers AI streaming response format
                if (parsedData['response'] != null) {
                  final newContent = parsedData['response'] as String;
                  fullResponse += newContent;
                  yield _cleanResponse(newContent);
                }
              } catch (e) {
                developer.log(
                  'Error decoding JSON chunk: $e, line: $line',
                  name: 'CloudflareAI/StreamError',
                );
              }
            }
          }
        }
        // Add the full response to history after streaming
        conversationHistory.add({
          'role': 'assistant',
          'content': _cleanResponse(fullResponse),
        });
      } else {
        final errorBody = await response.stream.bytesToString();
        developer.log(
          'Error response: $errorBody',
          name: 'CloudflareAI/Error',
          error: 'Status code: ${response.statusCode}',
        );
        throw Exception('Failed to get response: ${response.statusCode}');
      }
    } catch (e) {
      developer.log(
        'Error in getChatCompletion: $e',
        name: 'CloudflareAI/Error',
        error: e,
      );
      throw Exception('Error: $e');
    }
  }

  @override
  void onInit() {
    super.onInit();
    conversationHistory.add({
      'role': 'system',
      'content':
          'You are a helpful AI assistant. Respond in a friendly and concise manner. When using emojis, use proper Unicode emojis.',
    });
  }

  @override
  void onClose() {
    conversationHistory.clear();
    super.onClose();
  }
}
