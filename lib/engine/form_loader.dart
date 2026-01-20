import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/form_definition.dart';

/// Static utility class for loading computation specifications from JSON assets
class FormLoader {
  // Private constructor to prevent instantiation
  FormLoader._();

  /// Loads a form definition from the specified asset path
  /// 
  /// Throws:
  /// - [Exception] if asset cannot be loaded
  /// - [FormatException] if JSON is malformed
  /// - [ArgumentError] if required fields are missing
  static Future<FormDefinition> loadForm(String assetPath) async {
    try {
      // Load JSON string from assets
      final jsonString = await rootBundle.loadString(assetPath);
      
      // Parse and convert to FormDefinition
      return loadFormFromJson(jsonString);
    } catch (e) {
      throw Exception('Failed to load form from asset: $e');
    }
  }

  /// Loads a form definition from a JSON string
  /// 
  /// Throws:
  /// - [FormatException] if JSON is malformed
  /// - [ArgumentError] if required fields are missing
  static FormDefinition loadFormFromJson(String jsonString) {
    try {
      // Parse JSON string to Map
      final jsonMap = json.decode(jsonString) as Map<String, dynamic>;
      
      // Convert to FormDefinition model
      return FormDefinition.fromJson(jsonMap);
    } on FormatException catch (e) {
      throw Exception('Invalid JSON format: ${e.message}');
    } on ArgumentError catch (e) {
      throw Exception('Invalid form structure: ${e.message}');
    } catch (e) {
      throw Exception('Failed to parse form JSON: $e');
    }
  }
}
