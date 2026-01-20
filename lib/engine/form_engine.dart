import 'package:flutter/foundation.dart';
import '../models/form_definition.dart';
import '../models/schema_issue.dart';
import 'computed_recalculator.dart';
import 'engine_state.dart';
import 'explain/explain_builder.dart';
import 'explain/explain_models.dart';
import 'form_loader.dart';
import 'form_schema_validator.dart';
import 'field_validator.dart';
import 'graph/dependency_graph.dart';
import 'graph/graph_issue.dart';
import 'rules/rule_engine.dart';
import 'rules/rule_issue.dart';
import 'rules/rule_result.dart';
import 'results/result_engine.dart';
import 'results/result_issue.dart';
import 'results/result_output.dart';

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
  
  /// Dependency graph for computed fields
  DependencyGraph? _dependencyGraph;
  
  /// Graph issues (cycles, unknown dependencies)
  List<GraphIssue> _graphIssues = [];
  
  /// Triggered rules results
  List<RuleResult> _triggeredRules = [];
  
  /// Rule evaluation issues
  List<RuleIssue> _ruleIssues = [];
  
  /// Result message outputs
  List<ResultOutput> _results = [];
  
  /// Result evaluation issues
  List<ResultIssue> _resultIssues = [];
  
  /// Explainability for computed fields
  Map<String, ComputedExplain> _computedExplains = {};

  // Getters
  FormDefinition? get formDefinition => _formDefinition;
  EngineState get state => _state;
  String? get errorMessage => _errorMessage;
  List<SchemaIssue> get schemaIssues => List.unmodifiable(_schemaIssues);
  String get currentFormAssetPath => _currentFormAssetPath;
  Map<String, dynamic> get values => Map.unmodifiable(_values);
  Map<String, String?> get fieldErrors => Map.unmodifiable(_fieldErrors);
  Map<String, String?> get computedErrors => Map.unmodifiable(_computedErrors);
  List<GraphIssue> get graphIssues => List.unmodifiable(_graphIssues);
  DependencyGraph? get dependencyGraph => _dependencyGraph;
  List<RuleResult> get triggeredRules => List.unmodifiable(_triggeredRules);
  List<RuleIssue> get ruleIssues => List.unmodifiable(_ruleIssues);
  List<ResultOutput> get results => List.unmodifiable(_results);
  List<ResultIssue> get resultIssues => List.unmodifiable(_resultIssues);
  Map<String, ComputedExplain> get computedExplains => Map.unmodifiable(_computedExplains);
  
  // Rule result getters
  List<RuleResult> get globalRules =>
      _triggeredRules.where((r) => r.isGlobal).toList();
  List<RuleResult> get ruleErrors =>
      _triggeredRules.where((r) => r.isError).toList();
  bool get hasRuleErrors => ruleErrors.isNotEmpty;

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
      
      // Initialize the form
      _initializeForm();
    } catch (e) {
      _errorMessage = e.toString();
      _state = EngineState.error;
      notifyListeners();
    }
  }

  /// Loads a computation specification from a JSON string
  Future<void> loadFormFromJson(String jsonString) async {
    _state = EngineState.loading;
    _errorMessage = null;
    _schemaIssues = [];
    notifyListeners();

    try {
      // Parse form from JSON string
      _formDefinition = FormLoader.loadFormFromJson(jsonString);
      
      // Initialize the form
      _initializeForm();
    } catch (e) {
      _errorMessage = e.toString();
      _state = EngineState.error;
      notifyListeners();
    }
  }

  /// Common initialization logic after loading form definition
  void _initializeForm() {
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
    
    // Initialize computed fields
    for (final computed in _formDefinition!.computed) {
      _values[computed.id] = null;
    }
    
    // Build dependency graph
    _dependencyGraph = DependencyGraph.build(_formDefinition!);
    _graphIssues = _dependencyGraph!.issues;
    
    _state = EngineState.ready;
    notifyListeners();
  }

  /// Gets the current value for a field
  dynamic getValue(String fieldId) {
    return _values[fieldId];
  }

  /// Sets the value for a field and triggers recomputation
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
    
    // Clear previous rule and result outputs when input changes
    _triggeredRules.clear();
    _ruleIssues.clear();
    _results.clear();
    _resultIssues.clear();
    
    // Incremental recompute on change (future feature)
    // For now, compute only on submit
    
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

  /// Computes all computed fields using dependency graph
  void computeAllComputedFields() {
    if (_formDefinition == null || _dependencyGraph == null) return;

    _computedErrors.clear();

    // If graph has cycles, mark cyclic nodes as errors
    if (_dependencyGraph!.hasErrors) {
      final cyclicNodes = _dependencyGraph!.nodesInCycles;
      for (final node in cyclicNodes) {
        _computedErrors[node] = 'Part of dependency cycle';
        _values[node] = null;
      }
      
      // Only compute non-cyclic nodes if we have a partial topo order
      if (_dependencyGraph!.topoOrder == null) {
        notifyListeners();
        return;
      }
    }

    // Use topological order for computation
    final topoOrder = _dependencyGraph!.topoOrder!;
    final targets = _dependencyGraph!.computedIds;

    final result = ComputedRecalculator.recompute(
      form: _formDefinition!,
      topoOrder: topoOrder,
      targets: targets,
      values: _values,
      decimalPrecision: _formDefinition!.settings.decimalPrecision,
    );

    // Update errors
    _computedErrors.addAll(result.errors);

    // Build explainability information
    _computedExplains = ExplainBuilder.buildAllComputedExplains(
      form: _formDefinition!,
      values: _values,
      computedErrors: _computedErrors,
      graphIssues: _graphIssues,
    );

    notifyListeners();
  }


  /// Evaluates all business rules
  void evaluateRules() {
    if (_formDefinition == null) return;

    _triggeredRules.clear();
    _ruleIssues.clear();

    // Evaluate rules
    final evaluation = RuleEngine.evaluate(
      form: _formDefinition!,
      values: _values,
    );

    _triggeredRules = evaluation.triggeredRules;
    _ruleIssues = evaluation.issues;

    // Merge field-targeted rule errors into fieldErrors
    for (final rule in evaluation.fieldTargetedRules) {
      if (rule.isError && rule.targetFieldId != null) {
        // Add rule error to field (keep existing validation error if present)
        final existingError = _fieldErrors[rule.targetFieldId];
        if (existingError == null) {
          _fieldErrors[rule.targetFieldId!] = rule.message;
        }
        // If validation error exists, rule error will show in global rules card
      }
    }

    notifyListeners();
  }

  /// Evaluates result messages
  void evaluateResults({bool isBlocked = false}) {
    if (_formDefinition == null) return;

    _results.clear();
    _resultIssues.clear();

    // Evaluate result messages
    final evaluation = ResultEngine.evaluate(
      form: _formDefinition!,
      values: _values,
      isBlocked: isBlocked,
    );

    _results = evaluation.outputs;
    _resultIssues = evaluation.issues;

    notifyListeners();
  }

  /// Submits the form after validation, computation, rules, and results evaluation
  /// Returns true if submission is successful (all fields valid and no rule errors)
  bool submit() {
    // Step 1: Validate all input fields
    final isValid = validateAll();
    if (!isValid) {
      // Clear results on validation failure
      _results.clear();
      _resultIssues.clear();
      return false;
    }

    // Step 2: Compute all computed fields
    computeAllComputedFields();

    // Step 3: Evaluate business rules
    evaluateRules();

    // Step 4: Check if any error-level rules triggered
    final isBlocked = hasRuleErrors;
    
    // Step 5: Evaluate result messages
    // Show results even if blocked (for messages with showWhenBlocked=true)
    evaluateResults(isBlocked: isBlocked);

    if (isBlocked) {
      return false; // Block submission
    }

    return true; // Success (warnings/info allowed)
  }

  /// Clears all values
  void clearValues() {
    for (final key in _values.keys) {
      _values[key] = null;
    }
    _fieldErrors.clear();
    _computedErrors.clear();
    _triggeredRules.clear();
    _ruleIssues.clear();
    _results.clear();
    _resultIssues.clear();
    _computedExplains.clear();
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
    _dependencyGraph = null;
    _graphIssues = [];
    _triggeredRules.clear();
    _ruleIssues.clear();
    _results.clear();
    _resultIssues.clear();
    _computedExplains.clear();
    notifyListeners();
  }

  /// Changes the current form asset path (for future form picker)
  void setFormAssetPath(String path) {
    _currentFormAssetPath = path;
  }
}
