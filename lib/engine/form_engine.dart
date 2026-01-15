import 'package:flutter/foundation.dart';
import '../models/form_definition.dart';
import '../models/schema_issue.dart';
import 'engine_state.dart';
import 'form_loader.dart';
import 'form_schema_validator.dart';

/// Core engine for managing form state and computation orchestration
/// 
/// This is the "brain" of the system that:
/// - Loads computation blueprints from JSON
/// - Validates schema
/// - Maintains live state of all field and computed values
/// - Will orchestrate computation and validation in future milestones
class FormEngine extends ChangeNotifier {
  /// Default form asset path
  static const String defaultFormAssetPath = 'assets/forms/average_calc.json';

  FormDefinition? _formDefinition;
  EngineState _state = EngineState.idle;
  String? _errorMessage;
  List<SchemaIssue> _schemaIssues = [];
  String _currentFormAssetPath = defaultFormAssetPath;
  
  /// Live state of all field and computed values
  final Map<String, dynamic> _values = {};

  // Getters
  FormDefinition? get formDefinition => _formDefinition;
  EngineState get state => _state;
  String? get errorMessage => _errorMessage;
  List<SchemaIssue> get schemaIssues => List.unmodifiable(_schemaIssues);
  String get currentFormAssetPath => _currentFormAssetPath;
  Map<String, dynamic> get values => Map.unmodifiable(_values);

  // Convenience getters
  bool get isIdle => _state.isIdle;
  bool get isLoading => _state.isLoading;
  bool get isReady => _state.isReady;
  bool get isError => _state.isError;
  bool get canRenderForm => _state.canRenderForm && !hasSchemaErrors;
  bool get hasSchemaErrors => FormSchemaValidator.hasErrors(_schemaIssues);

  /// Loads a computation specification from the given asset path
  Future<void> loadForm([String? assetPath]) async {
    final path = assetPath ?? _currentFormAssetPath;
    _currentFormAssetPath = path;
    
    _state = EngineState.loading;
    _errorMessage = null;
    _schemaIssues = [];
    notifyListeners();

    try {
      // Load form from JSON
      _formDefinition = await FormLoader.loadForm(path);
      
      // Validate schema
      _schemaIssues = FormSchemaValidator.validate(_formDefinition!);
      
      // If there are schema errors, set error state
      if (hasSchemaErrors) {
        _state = EngineState.error;
        _errorMessage = 'Form has schema validation errors';
        notifyListeners();
        return;
      }
      
      // Initialize values map with null for all fields
      _values.clear();
      for (final field in _formDefinition!.fields) {
        _values[field.id] = null;
      }
      
      // Initialize computed fields (will be calculated in future milestones)
      for (final computed in _formDefinition!.computed) {
        _values[computed.id] = null;
      }
      
      _state = EngineState.ready;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _state = EngineState.error;
      notifyListeners();
    }
  }

  /// Gets the current value for a field
  dynamic getValue(String fieldId) {
    return _values[fieldId];
  }

  /// Sets the value for a field and triggers recomputation (future milestone)
  void setValue(String fieldId, dynamic value) {
    if (!_values.containsKey(fieldId)) {
      throw ArgumentError('Field "$fieldId" does not exist in the form');
    }
    
    _values[fieldId] = value;
    
    // Future: Trigger dependency graph recomputation
    // Future: Validate constraints
    // Future: Execute rules
    
    notifyListeners();
  }

  /// Clears all values
  void clearValues() {
    for (final key in _values.keys) {
      _values[key] = null;
    }
    notifyListeners();
  }

  /// Resets the engine state
  void reset() {
    _formDefinition = null;
    _state = EngineState.idle;
    _errorMessage = null;
    _schemaIssues = [];
    _values.clear();
    notifyListeners();
  }

  /// Changes the current form asset path (for future form picker)
  void setFormAssetPath(String path) {
    _currentFormAssetPath = path;
  }
}
