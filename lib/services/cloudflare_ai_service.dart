import 'dart:convert';
import '../config.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'dart:developer' as developer;

/// Cloudflare Workers AI Service for chat completions
/// Uses @cf/meta/llama-3.2-1b-instruct - smallest/fastest model for cost efficiency
class CloudflareAIService extends GetxService {
  final String accountId = Config.cloudflareAccountId;
  final String apiToken = Config.cloudflareApiToken;

  // Cost-effective model: IBM Granite 4.0 H Micro
  static const String _model = '@cf/ibm-granite/granite-4.0-h-micro';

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
      // Debug: Check if credentials are loaded
      // Debug: Check if credentials are loaded (masked)
      developer.log(
        'Account ID loaded: ${accountId.isNotEmpty}, Token loaded: ${apiToken.isNotEmpty}',
        name: 'CloudflareAI/Debug',
      );
      // Masked URL logging
      developer.log('Requesting model: $_model', name: 'CloudflareAI/Debug');

      if (accountId.isEmpty || apiToken.isEmpty) {
        developer.log(
          'ERROR: Cloudflare credentials are empty! Check config.json and --dart-define-from-file',
          name: 'CloudflareAI/Error',
        );
        yield 'Error: API credentials not configured. Please check your config.json file.';
        return;
      }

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

      developer.log(
        'Response status: ${response.statusCode}',
        name: 'CloudflareAI/Debug',
      );

      if (response.statusCode == 200) {
        String fullResponse = '';
        String buffer = ''; // Buffer for incomplete lines

        await for (var chunk in response.stream.transform(utf8.decoder)) {
          buffer += chunk;

          final lines = buffer.split('\n');
          // Keep the last part in buffer
          for (int i = 0; i < lines.length - 1; i++) {
            final texts = _processChunkLine(lines[i]);
            for (final text in texts) {
              fullResponse += text;
              yield text;
            }
          }
          buffer = lines.last;
        }

        // Process any remaining buffer
        if (buffer.trim().isNotEmpty) {
          final texts = _processChunkLine(buffer);
          for (final text in texts) {
            fullResponse += text;
            yield text;
          }
        }

        // Add the full response to history after streaming
        if (fullResponse.isNotEmpty) {
          conversationHistory.add({
            'role': 'assistant',
            'content': _cleanResponse(fullResponse),
          });
        }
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

  // Helper to process a single SSE line
  List<String> _processChunkLine(String line) {
    if (line.trim().isEmpty) return [];
    if (line.startsWith('data: ')) {
      final data = line.substring(6).trim();
      if (data == '[DONE]') return [];

      try {
        final Map<String, dynamic> parsedData = jsonDecode(data);
        if (parsedData['choices'] != null &&
            (parsedData['choices'] as List).isNotEmpty) {
          // Handle standard OpenAI/Cloudflare format
          final delta = parsedData['choices'][0]['delta'];
          if (delta != null && delta['content'] != null) {
            return [_cleanResponse(delta['content'].toString())];
          }
        }
        // Handle Workers AI specific format if different
        if (parsedData['response'] != null) {
          return [_cleanResponse(parsedData['response'].toString())];
        }
      } catch (e) {
        developer.log(
          'Error decoding JSON chunk: $e, line: $line',
          name: 'CloudflareAI/StreamError',
        );
      }
    }
    return [];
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
