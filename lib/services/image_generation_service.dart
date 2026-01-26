import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import '../config.dart';
import '../models/image_generation_model.dart';

/// Image generation service using Cloudflare Workers AI
/// Uses FLUX.1 schnell model for fast, cost-effective image generation
class ImageGenerationService {
  static const int _maxRetries = 3;
  static const Duration _retryDelay = Duration(seconds: 2);

  late final Dio _dio;
  late final String _accountId;
  late final String _apiToken;

  // Cost-effective model: FLUX.1 schnell (fast, 4 steps)
  static const String _model = '@cf/black-forest-labs/flux-1-schnell';

  ImageGenerationService() {
    _accountId = Config.cloudflareAccountId;
    _apiToken = Config.cloudflareApiToken;

    _dio = Dio(
      BaseOptions(
        baseUrl:
            'https://api.cloudflare.com/client/v4/accounts/$_accountId/ai/run/',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 120),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiToken',
        },
      ),
    );

    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        requestHeader: false, // Hide headers (contains Auth token)
        responseHeader: true,
        responseBody:
            false, // Binary response - keeping false to avoid console flooding
        error: true,
        logPrint: (object) => log(object.toString()),
      ),
    );
  }

  Future<String> generateImage(
    String prompt, {
    String negativePrompt = '',
    String size = '1024x1024',
    String outputFormat = 'png',
    String? sourceImageBase64,
    double imageStrength = 0.8,
    ImageGenerationMode? mode,
  }) async {
    // Debug: Log credentials status
    log(
      'ImageGen - Account ID loaded: ${_accountId.isNotEmpty}, Token loaded: ${_apiToken.isNotEmpty}',
    );
    log('ImageGen - Prompt: $prompt');

    if (_accountId.isEmpty || _apiToken.isEmpty) {
      log('ERROR: Cloudflare credentials are empty! Check config.json');
      throw Exception(
        'Cloudflare credentials not found. Please check your config.json file and ensure you are running with --dart-define-from-file=config.json',
      );
    }

    // Parse size
    final sizeParts = size.split('x');
    final width = int.tryParse(sizeParts[0]) ?? 1024;
    final height =
        int.tryParse(sizeParts.length > 1 ? sizeParts[1] : sizeParts[0]) ??
        1024;

    // Build prompt with mode if specified
    String finalPrompt = prompt;
    if (mode != null) {
      finalPrompt = '$prompt, ${mode.toPromptString()}';
    }

    // Cloudflare FLUX request format
    final requestData = {
      'prompt': finalPrompt,
      'num_steps': 4, // FLUX schnell uses 4 steps for speed
      'width': width,
      'height': height,
    };

    int retryCount = 0;
    DioException? lastError;

    while (retryCount < _maxRetries) {
      try {
        log('Starting image generation request (attempt ${retryCount + 1})...');
        final stopwatch = Stopwatch()..start();

        final response = await _dio.post(
          _model,
          data: requestData,
          options: Options(
            responseType:
                ResponseType.bytes, // Get raw bytes to check parsing manually
            validateStatus: (status) =>
                true, // Handle errors manually to parse JSON body
          ),
        );

        stopwatch.stop();
        log('Request completed in ${stopwatch.elapsed.inSeconds} seconds');
        log('Response Status: ${response.statusCode}');
        log('Response Content-Type: ${response.headers.value('content-type')}');

        if (response.data == null) {
          throw Exception('Received null response from server');
        }

        final contentType = response.headers.value('content-type') ?? '';
        final bytes = response.data as List<int>;

        // Handle JSON response (could be error or base64 wrapped)
        if (contentType.contains('application/json') ||
            response.statusCode != 200) {
          try {
            final jsonString = utf8.decode(bytes);
            log('JSON Response: $jsonString');
            final json = jsonDecode(jsonString);

            if (json is Map && json['success'] == false) {
              final errors = json['errors'] as List?;
              if (errors != null && errors.isNotEmpty) {
                final msg = errors.first['message'];
                throw Exception('Cloudflare Error: $msg');
              }
            }

            // Some models might return {"result": {"image": "<base64>"}}
            if (json is Map && json['result'] != null) {
              final result = json['result'];
              if (result is Map && result['image'] != null) {
                return 'data:image/png;base64,${result['image']}';
              }
              // If result is just the base64 string
              if (result is String) {
                return 'data:image/png;base64,$result';
              }
            }

            // If we are here and status is not 200, throw
            if (response.statusCode != 200) {
              throw Exception(
                'API Error: ${response.statusCode} - $jsonString',
              );
            }
          } catch (e) {
            // If parsing JSON fails but status was error
            if (response.statusCode != 200) {
              throw Exception(
                'API Error ${response.statusCode}: ${utf8.decode(bytes, allowMalformed: true)}',
              );
            }
            // If status was 200 but not valid JSON, maybe it's binary but wrong content-type?
            // Proceed to try as binary if status 200
          }
        }

        // Assume binary PNG if successful and not handled above
        final base64Image = base64Encode(bytes);
        return 'data:image/png;base64,$base64Image';
      } on DioException catch (e) {
        lastError = e;
        log('Dio Error Details (attempt ${retryCount + 1}):');
        log('Message: ${e.message}');
        log('Error Type: ${e.type}');
        log('Status Code: ${e.response?.statusCode}');

        // Check for specific errors
        if (e.response != null && e.response!.statusCode != null) {
          final statusCode = e.response!.statusCode!;
          if (statusCode == 400) {
            // Bad request - likely content moderation
            String errorMessage = 'Invalid request';
            try {
              final errorData = e.response?.data;
              if (errorData is Map && errorData['errors'] != null) {
                errorMessage = errorData['errors'].toString();
              }
            } catch (_) {}
            throw Exception('Content moderation error: $errorMessage');
          }
          if (statusCode == 401 || statusCode == 403) {
            throw Exception(
              'Authentication failed. Check your Cloudflare API token.',
            );
          }
          rethrow;
        }

        // For network-related errors, retry after delay
        if (retryCount < _maxRetries - 1) {
          log('Retrying in ${_retryDelay.inSeconds} seconds...');
          await Future.delayed(_retryDelay);
          retryCount++;
          continue;
        }
      } catch (e) {
        log('Error generating image: $e');
        throw Exception('Failed to generate image: $e');
      }
    }

    // If we've exhausted all retries, throw a user-friendly error
    String errorMessage = 'Failed to connect to the image generation service. ';
    if (lastError?.error is SocketException) {
      errorMessage += 'Please check your internet connection and try again.';
    } else if (lastError?.type == DioExceptionType.connectionTimeout) {
      errorMessage += 'The connection timed out. Please try again.';
    } else if (lastError?.message?.contains('Connection reset by peer') ??
        false) {
      errorMessage +=
          'The connection was reset. Please try again in a few moments.';
    } else {
      errorMessage += 'Please try again later.';
    }

    throw Exception(errorMessage);
  }
}

// Helper functions
int min(int a, int b) => a < b ? a : b;
int max(int a, int b) => a > b ? a : b;
