import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/schema_gen_config.dart';

/// Thrown when the schema generation API returns an error.
class SchemaGenerationException implements Exception {
  SchemaGenerationException({required this.message, required this.code});

  final String message;
  final String code;

  @override
  String toString() => 'SchemaGenerationException($code): $message';
}

/// Response from successful schema generation.
class SchemaGenerationResult {
  const SchemaGenerationResult({required this.schema});

  final Map<String, dynamic> schema;
}

/// Calls the schema generation API (Firebase Cloud Function + Gemini).
class SchemaGenerationService {
  SchemaGenerationService({String? baseUrl})
      : _baseUrl = baseUrl ?? SchemaGenConfig.schemaGenUrl;

  final String _baseUrl;

  /// Generates a calculator JSON schema from a user prompt.
  ///
  /// [prompt]: User description (max [SchemaGenConfig.maxPromptLength] chars).
  /// [language]: Optional language code for labels (e.g. "en", "ar").
  ///
  /// Throws [SchemaGenerationException] on API error.
  Future<SchemaGenerationResult> generate({
    required String prompt,
    String? language,
  }) async {
    if (_baseUrl.isEmpty) {
      throw SchemaGenerationException(
        message: 'Schema generation URL is not configured',
        code: 'INVALID_REQUEST',
      );
    }

    final uri = Uri.parse(_baseUrl);
    final body = <String, dynamic>{
      'prompt': prompt.trim(),
      if (language != null && language.trim().isNotEmpty) 'language': language.trim(),
    };

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final schema = decoded['schema'];
      if (schema is! Map<String, dynamic>) {
        throw SchemaGenerationException(
          message: 'Invalid response: missing or invalid schema',
          code: 'INVALID_SCHEMA',
        );
      }
      return SchemaGenerationResult(schema: schema);
    }

    String message = 'Request failed';
    String code = 'INTERNAL_ERROR';
    try {
      final err = jsonDecode(response.body) as Map<String, dynamic>?;
      if (err != null) {
        message = err['error'] as String? ?? message;
        code = err['code'] as String? ?? code;
      }
    } catch (_) {}

    throw SchemaGenerationException(message: message, code: code);
  }
}
