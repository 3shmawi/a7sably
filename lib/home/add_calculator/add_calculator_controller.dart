import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/drift_calculator_repository.dart';
import '../../data/models/calculator_summary.dart';
import '../../engine/validation/form_schema_validator.dart';
import '../../engine/validation/validation_error.dart';

/// Controller for Add Calculator screen
class AddCalculatorController extends ChangeNotifier {
  final DriftCalculatorRepository _repository;

  AddCalculatorController(this._repository);

  String _text = '';
  bool _isValidating = false;
  ValidationReport? _report;
  Map<String, dynamic>? _parsedJson;
  String? _jsonParseError;
  String _selectedIconName = '🧮'; // Default emoji icon
  bool _setAsDefault = false;
  DateTime? _lastValidated;

  // Getters
  String get text => _text;
  bool get isValidating => _isValidating;
  ValidationReport? get report => _report;
  Map<String, dynamic>? get parsedJson => _parsedJson;
  String? get jsonParseError => _jsonParseError;
  String get selectedIconName => _selectedIconName;
  bool get setAsDefault => _setAsDefault;
  DateTime? get lastValidated => _lastValidated;

  bool get isValid => _report != null && _report!.isValid && _jsonParseError == null;
  bool get canSave => isValid && !_isValidating;

  /// Update text
  void setText(String value) {
    _text = value;
    // Clear validation when text changes
    _report = null;
    _parsedJson = null;
    _jsonParseError = null;
    _lastValidated = null;
    notifyListeners();
  }

  /// Paste from clipboard
  Future<void> pasteFromClipboard() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      if (data?.text != null) {
        setText(data!.text!);
      }
    } catch (e) {
      debugPrint('Failed to paste from clipboard: $e');
    }
  }

  /// Clear text
  void clear() {
    _text = '';
    _report = null;
    _parsedJson = null;
    _jsonParseError = null;
    _lastValidated = null;
    notifyListeners();
  }

  /// Format JSON (pretty print)
  void formatJson() {
    if (_text.isEmpty) return;

    try {
      final json = jsonDecode(_text);
      const encoder = JsonEncoder.withIndent('  ');
      _text = encoder.convert(json);
      notifyListeners();
    } catch (e) {
      // If can't format, leave as is
      debugPrint('Failed to format JSON: $e');
    }
  }

  /// Validate the JSON
  Future<void> validate() async {
    if (_text.isEmpty) {
      _jsonParseError = 'Please enter JSON content';
      _report = null;
      _parsedJson = null;
      notifyListeners();
      return;
    }

    _isValidating = true;
    _jsonParseError = null;
    notifyListeners();

    try {
      // Parse JSON
      final json = jsonDecode(_text) as Map<String, dynamic>;
      _parsedJson = json;
      _jsonParseError = null;

      // Validate schema
      _report = FormSchemaValidator.validate(json, strict: true);
      _lastValidated = DateTime.now();
    } on FormatException catch (e) {
      _jsonParseError = 'Invalid JSON: ${e.message}';
      _report = null;
      _parsedJson = null;
    } catch (e) {
      _jsonParseError = 'Error parsing JSON: $e';
      _report = null;
      _parsedJson = null;
    } finally {
      _isValidating = false;
      notifyListeners();
    }
  }

  /// Set selected icon
  void setIcon(String iconName) {
    _selectedIconName = iconName;
    notifyListeners();
  }

  /// Toggle set as default
  void toggleSetAsDefault(bool value) {
    _setAsDefault = value;
    notifyListeners();
  }

  /// Save calculator to repository
  Future<CalculatorSummary?> save() async {
    if (!canSave) return null;

    try {
      final calculator = await _repository.addInlineCalculator(
        jsonInline: _text,
        iconName: _selectedIconName,
        setAsDefault: _setAsDefault,
      );
      return calculator;
    } catch (e) {
      debugPrint('Failed to save calculator: $e');
      rethrow;
    }
  }
}
