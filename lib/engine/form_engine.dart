import 'package:flutter/foundation.dart';
import '../models/form_definition.dart';
import '../models/schema_issue.dart';
import 'engine_state.dart';
import 'form_loader.dart';
import 'form_schema_validator.dart';
import 'field_validator.dart';
import 'expression/evaluator.dart';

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
  
  /// Validation errors per field (fieldId -> error message)
  final Map<String, String?> _fieldErrors = {};
  
  /// Computation errors per computed field (computedId -> error message)
  final Map<String, String?> _computedErrors = {};

  // Getters
  FormDefinition? get formDefinition => _formDefinition;
  EngineState get state => _state;
  String? get errorMessage => _errorMessage;
  List<SchemaIssue> get schemaIssues => List.unmodifiable(_schemaIssues);
  String get currentFormAssetPath => _currentFormAssetPath;
  Map<String, dynamic> get values => Map.unmodifiable(_values);
  Map<String, String?> get fieldErrors => Map.unmodifiable(_fieldErrors);
  Map<String, String?> get computedErrors => Map.unmodifiable(_computedErrors);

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
    
    // Clear error on change if validateOn is "change"
    final validateOn = _formDefinition?.settings.validateOn ?? 'submit';
    if (validateOn == 'change') {
      // Validate this field immediately
      final field = _formDefinition?.fields.firstWhere((f) => f.id == fieldId);
      if (field != null) {
        final error = FieldValidator.validate(field, value);
        _fieldErrors[fieldId] = error;
      }
    } else {
      // Clear error on change for better UX
      _fieldErrors[fieldId] = null;
    }
    
    // Future: Trigger dependency graph recomputation
    // Future: Execute rules
    
    notifyListeners();
  }

  /// Gets the validation error for a field, if any
  String? getError(String fieldId) {
    return _fieldErrors[fieldId];
  }

  /// Clears the validation error for a field
  void clearError(String fieldId) {
    _fieldErrors[fieldId] = null;
    notifyListeners();
  }

  /// Validates all input fields and returns true if all are valid
  bool validateAll() {
    if (_formDefinition == null) {
      return false;
    }

    _fieldErrors.clear();
    bool allValid = true;

    // Validate only input fields, not computed fields
    for (final field in _formDefinition!.fields) {
      final value = _values[field.id];
      final error = FieldValidator.validate(field, value);
      
      if (error != null) {
        _fieldErrors[field.id] = error;
        allValid = false;
      }
    }

    notifyListeners();
    return allValid;
  }

  /// Computes all computed fields based on current values
  void computeAllComputedFields() {
    if (_formDefinition == null) return;

    _computedErrors.clear();

    // Create context from current values (inputs + already-computed)
    final context = Map<String, dynamic>.from(_values);

    // Process computed fields in JSON order
    for (final computed in _formDefinition!.computed) {
      try {
        // Check if all dependencies are available
        bool allDepsAvailable = true;
        for (final depId in computed.dependsOn) {
          if (!context.containsKey(depId)) {
            _computedErrors[computed.id] = 'Dependency "$depId" not found';
            allDepsAvailable = false;
            break;
          }
        }

        if (!allDepsAvailable) {
          _values[computed.id] = null;
          continue;
        }

        // Check if any dependency is null
        bool anyDepNull = false;
        for (final depId in computed.dependsOn) {
          if (context[depId] == null) {
            anyDepNull = true;
            break;
          }
        }

        if (anyDepNull) {
          // Dependencies are null, result is null (not an error)
          _values[computed.id] = null;
          continue;
        }

        // Evaluate expression
        final result = ExpressionEvaluator.evaluateSafe(
          computed.expression,
          context,
        );

        if (result['error'] != null) {
          _computedErrors[computed.id] = result['error'] as String;
          _values[computed.id] = null;
        } else {
          var value = result['value'];
          
          // Apply decimal precision if type is number
          if (computed.type == 'number' && value != null) {
            final precision = _formDefinition!.settings.decimalPrecision;
            if (precision != null) {
              value = double.parse(value.toStringAsFixed(precision));
            }
          }
          
          _values[computed.id] = value;
          // Update context for next computed fields
          context[computed.id] = value;
        }
      } catch (e) {
        _computedErrors[computed.id] = 'Computation failed: $e';
        _values[computed.id] = null;
      }
    }

    notifyListeners();
  }

  /// Submits the form after validation and computes results
  /// Returns true if submission is successful (all fields valid)
  bool submit() {
    final isValid = validateAll();
    
    if (isValid) {
      // Compute all computed fields after successful validation
      computeAllComputedFields();
    }
    
    return isValid;
  }

  /// Clears all values
  void clearValues() {
    for (final key in _values.keys) {
      _values[key] = null;
    }
    _fieldErrors.clear();
    _computedErrors.clear();
    notifyListeners();
  }

  /// Resets the engine state
  void reset() {
    _formDefinition = null;
    _state = EngineState.idle;
    _errorMessage = null;
    _schemaIssues = [];
    _values.clear();
    _fieldErrors.clear();
    _computedErrors.clear();
    notifyListeners();
  }

  /// Changes the current form asset path (for future form picker)
  void setFormAssetPath(String path) {
    _currentFormAssetPath = path;
  }
}
