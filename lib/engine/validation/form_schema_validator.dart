import '../expression/parser.dart';
import '../expression/tokenizer.dart';
import '../graph/dependency_graph.dart';
import '../graph/graph_issue.dart';
import '../../models/form_definition.dart';
import 'validation_error.dart';

/// Comprehensive validator for calculator JSON schema
/// 
/// Validates:
/// - Root structure and required fields
/// - Settings enums and constraints
/// - Field definitions and types
/// - Computed dependencies and cycles
/// - Rules and result messages
/// - Expression parseability
/// - ID uniqueness and references
class FormSchemaValidator {
  // Private constructor - static methods only
  FormSchemaValidator._();

  /// Allowed field types
  static const allowedFieldTypes = {
    'number',
    'text',
    'email',
    'phone',
    'date',
    'dropdown',
    'checkbox',
  };

  /// Allowed keyboard types
  static const allowedKeyboardTypes = {
    'number',
    'text',
    'email',
    'phone',
  };

  /// Allowed validation modes
  static const allowedValidateOn = {
    'submit',
    'change',
    'blur',
  };

  /// Allowed result strategies
  static const allowedResultStrategies = {
    'firstMatch',
    'allMatches',
  };

  /// Allowed severity levels
  static const allowedSeverities = {
    'error',
    'warning',
    'info',
  };

  /// Allowed result message types
  static const allowedResultMessageTypes = {
    'success',
    'info',
    'warning',
    'error',
  };

  /// ID regex pattern
  static final idPattern = RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$');

  /// Validates a calculator JSON schema
  /// 
  /// [json] - The parsed JSON map to validate
  /// [strict] - If true, enables strict expression validation
  /// 
  /// Returns a [ValidationReport] with isValid and any errors/warnings
  static ValidationReport validate(
    Map<String, dynamic> json, {
    bool strict = true,
  }) {
    final errors = <ValidationError>[];
    final stats = <String, int>{};

    // Validate root structure
    _validateRoot(json, errors);

    if (errors.any((e) => e.severity.isError)) {
      // If root validation failed critically, return early
      return ValidationReport.failure(errors: errors, stats: stats);
    }

    // Validate each section
    _validateSettings(json['settings'], errors);
    
    final fieldIds = _validateFields(json['fields'], errors);
    stats['fields'] = (json['fields'] as List?)?.length ?? 0;

    final computedIds = _validateComputed(
      json['computed'],
      fieldIds,
      errors,
    );
    stats['computed'] = (json['computed'] as List?)?.length ?? 0;

    // Check for global ID uniqueness
    _validateGlobalIdUniqueness(fieldIds, computedIds, errors);

    // Validate dependency graph for cycles
    if (json['computed'] != null && errors.where((e) => e.severity.isError).isEmpty) {
      _validateDependencyGraph(json, fieldIds, computedIds, errors);
    }

    _validateRules(json['rules'], fieldIds, errors);
    stats['rules'] = (json['rules'] as List?)?.length ?? 0;

    _validateResultMessages(json['resultMessages'], fieldIds, computedIds, errors);
    stats['resultMessages'] = (json['resultMessages'] as List?)?.length ?? 0;

    // Strict expression validation
    if (strict) {
      _validateExpressions(json, errors);
    }

    // Determine if valid (no errors, only warnings/info allowed)
    final isValid = !errors.any((e) => e.severity.isError);

    return ValidationReport(
      isValid: isValid,
      errors: errors,
      stats: stats,
    );
  }

  /// Validates root structure
  static void _validateRoot(
    Map<String, dynamic> json,
    List<ValidationError> errors,
  ) {
    // schemaVersion required
    if (!json.containsKey('schemaVersion')) {
      errors.add(ValidationError.error(
        path: '\$',
        message: 'Missing required field "schemaVersion"',
        hint: 'Add "schemaVersion": 1',
      ));
    } else if (json['schemaVersion'] is! int) {
      errors.add(ValidationError.error(
        path: '\$.schemaVersion',
        message: 'schemaVersion must be an integer',
      ));
    } else if (json['schemaVersion'] != 1) {
      errors.add(ValidationError.error(
        path: '\$.schemaVersion',
        message: 'schemaVersion must be 1 (current version)',
        hint: 'Only version 1 is currently supported',
      ));
    }

    // formId required
    if (!json.containsKey('formId')) {
      errors.add(ValidationError.error(
        path: '\$',
        message: 'Missing required field "formId"',
      ));
    } else if (json['formId'] is! String || (json['formId'] as String).isEmpty) {
      errors.add(ValidationError.error(
        path: '\$.formId',
        message: 'formId must be a non-empty string',
      ));
    }

    // title required
    if (!json.containsKey('title')) {
      errors.add(ValidationError.error(
        path: '\$',
        message: 'Missing required field "title"',
      ));
    } else if (json['title'] is! String || (json['title'] as String).isEmpty) {
      errors.add(ValidationError.error(
        path: '\$.title',
        message: 'title must be a non-empty string',
      ));
    }

    // description recommended
    if (!json.containsKey('description')) {
      errors.add(ValidationError.warning(
        path: '\$',
        message: 'Missing recommended field "description"',
        hint: 'Adding a description helps users understand the calculator',
      ));
    }

    // fields required and non-empty
    if (!json.containsKey('fields')) {
      errors.add(ValidationError.error(
        path: '\$',
        message: 'Missing required field "fields"',
      ));
    } else if (json['fields'] is! List) {
      errors.add(ValidationError.error(
        path: '\$.fields',
        message: 'fields must be an array',
      ));
    } else if ((json['fields'] as List).isEmpty) {
      errors.add(ValidationError.error(
        path: '\$.fields',
        message: 'fields array must not be empty',
        hint: 'At least one input field is required',
      ));
    }
  }

  /// Validates settings object
  static void _validateSettings(
    dynamic settings,
    List<ValidationError> errors,
  ) {
    if (settings == null) return;

    if (settings is! Map<String, dynamic>) {
      errors.add(ValidationError.error(
        path: '\$.settings',
        message: 'settings must be an object',
      ));
      return;
    }

    // validateOn
    if (settings.containsKey('validateOn')) {
      final value = settings['validateOn'];
      if (value is! String || !allowedValidateOn.contains(value)) {
        errors.add(ValidationError.error(
          path: '\$.settings.validateOn',
          message: 'validateOn must be one of: ${allowedValidateOn.join(", ")}',
        ));
      }
    }

    // decimalPrecision
    if (settings.containsKey('decimalPrecision')) {
      final value = settings['decimalPrecision'];
      if (value is! int) {
        errors.add(ValidationError.error(
          path: '\$.settings.decimalPrecision',
          message: 'decimalPrecision must be an integer',
        ));
      } else if (value < 0 || value > 6) {
        errors.add(ValidationError.error(
          path: '\$.settings.decimalPrecision',
          message: 'decimalPrecision must be between 0 and 6',
        ));
      }
    }

    // submitButtonText
    if (settings.containsKey('submitButtonText')) {
      final value = settings['submitButtonText'];
      if (value is! String || value.isEmpty) {
        errors.add(ValidationError.error(
          path: '\$.settings.submitButtonText',
          message: 'submitButtonText must be a non-empty string',
        ));
      }
    }

    // resultStrategy
    if (settings.containsKey('resultStrategy')) {
      final value = settings['resultStrategy'];
      if (value is! String || !allowedResultStrategies.contains(value)) {
        errors.add(ValidationError.error(
          path: '\$.settings.resultStrategy',
          message: 'resultStrategy must be one of: ${allowedResultStrategies.join(", ")}',
        ));
      }
    }

    // currencyCode
    if (settings.containsKey('currencyCode')) {
      final value = settings['currencyCode'];
      if (value is! String || value.length != 3) {
        errors.add(ValidationError.error(
          path: '\$.settings.currencyCode',
          message: 'currencyCode must be a 3-character string (e.g., "USD")',
        ));
      }
    }
  }

  /// Validates fields array and returns set of field IDs
  static Set<String> _validateFields(
    dynamic fields,
    List<ValidationError> errors,
  ) {
    final fieldIds = <String>{};

    if (fields == null || fields is! List) {
      return fieldIds;
    }

    for (var i = 0; i < fields.length; i++) {
      final field = fields[i];
      final path = '\$.fields[$i]';

      if (field is! Map<String, dynamic>) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Field must be an object',
        ));
        continue;
      }

      // id required
      if (!field.containsKey('id')) {
        errors.add(ValidationError.error(
          path: '$path',
          message: 'Missing required field "id"',
        ));
      } else {
        final id = field['id'];
        if (id is! String) {
          errors.add(ValidationError.error(
            path: '$path.id',
            message: 'id must be a string',
          ));
        } else if (!idPattern.hasMatch(id)) {
          errors.add(ValidationError.error(
            path: '$path.id',
            message: 'id must match pattern: letters/underscore/digits (e.g., "my_field_1")',
          ));
        } else if (fieldIds.contains(id)) {
          errors.add(ValidationError.error(
            path: '$path.id',
            message: 'Duplicate field id "$id"',
            hint: 'Each field must have a unique id',
          ));
        } else {
          fieldIds.add(id);
        }
      }

      // label required
      if (!field.containsKey('label')) {
        errors.add(ValidationError.error(
          path: '$path',
          message: 'Missing required field "label"',
        ));
      } else if (field['label'] is! String || (field['label'] as String).isEmpty) {
        errors.add(ValidationError.error(
          path: '$path.label',
          message: 'label must be a non-empty string',
        ));
      }

      // type required
      if (!field.containsKey('type')) {
        errors.add(ValidationError.error(
          path: '$path',
          message: 'Missing required field "type"',
        ));
      } else {
        final type = field['type'];
        if (type is! String || !allowedFieldTypes.contains(type)) {
          errors.add(ValidationError.error(
            path: '$path.type',
            message: 'type must be one of: ${allowedFieldTypes.join(", ")}',
          ));
        }
      }

      // required field
      if (!field.containsKey('required')) {
        errors.add(ValidationError.warning(
          path: '$path',
          message: 'Missing "required" field (defaults to false)',
        ));
      } else if (field['required'] is! bool) {
        errors.add(ValidationError.error(
          path: '$path.required',
          message: 'required must be a boolean',
        ));
      }

      // ui.keyboard
      if (field.containsKey('ui') && field['ui'] is Map) {
        final ui = field['ui'] as Map;
        if (ui.containsKey('keyboard')) {
          final keyboard = ui['keyboard'];
          if (keyboard is! String || !allowedKeyboardTypes.contains(keyboard)) {
            errors.add(ValidationError.error(
              path: '$path.ui.keyboard',
              message: 'keyboard must be one of: ${allowedKeyboardTypes.join(", ")}',
            ));
          }
        }
      }

      // Type-specific constraints
      if (field['type'] == 'number' && field.containsKey('constraints')) {
        _validateNumberConstraints(field['constraints'], '$path.constraints', errors);
      } else if (['text', 'email', 'phone'].contains(field['type']) &&
          field.containsKey('constraints')) {
        _validateTextConstraints(field['constraints'], '$path.constraints', errors);
      }
    }

    return fieldIds;
  }

  /// Validates number field constraints
  static void _validateNumberConstraints(
    dynamic constraints,
    String path,
    List<ValidationError> errors,
  ) {
    if (constraints is! Map<String, dynamic>) {
      errors.add(ValidationError.error(
        path: path,
        message: 'constraints must be an object',
      ));
      return;
    }

    if (constraints.containsKey('min') && constraints['min'] is! num) {
      errors.add(ValidationError.error(
        path: '$path.min',
        message: 'min must be a number',
      ));
    }

    if (constraints.containsKey('max') && constraints['max'] is! num) {
      errors.add(ValidationError.error(
        path: '$path.max',
        message: 'max must be a number',
      ));
    }

    if (constraints.containsKey('step') && constraints['step'] is! num) {
      errors.add(ValidationError.error(
        path: '$path.step',
        message: 'step must be a number',
      ));
    }

    // Validate min < max
    if (constraints.containsKey('min') &&
        constraints.containsKey('max') &&
        constraints['min'] is num &&
        constraints['max'] is num) {
      if ((constraints['min'] as num) > (constraints['max'] as num)) {
        errors.add(ValidationError.error(
          path: path,
          message: 'min cannot be greater than max',
        ));
      }
    }
  }

  /// Validates text field constraints
  static void _validateTextConstraints(
    dynamic constraints,
    String path,
    List<ValidationError> errors,
  ) {
    if (constraints is! Map<String, dynamic>) {
      errors.add(ValidationError.error(
        path: path,
        message: 'constraints must be an object',
      ));
      return;
    }

    if (constraints.containsKey('minLength') && constraints['minLength'] is! int) {
      errors.add(ValidationError.error(
        path: '$path.minLength',
        message: 'minLength must be an integer',
      ));
    }

    if (constraints.containsKey('maxLength') && constraints['maxLength'] is! int) {
      errors.add(ValidationError.error(
        path: '$path.maxLength',
        message: 'maxLength must be an integer',
      ));
    }

    if (constraints.containsKey('pattern') && constraints['pattern'] is! String) {
      errors.add(ValidationError.error(
        path: '$path.pattern',
        message: 'pattern must be a string (regex pattern)',
      ));
    }
  }

  /// Validates computed array and returns set of computed IDs
  static Set<String> _validateComputed(
    dynamic computed,
    Set<String> fieldIds,
    List<ValidationError> errors,
  ) {
    final computedIds = <String>{};

    if (computed == null) return computedIds;

    if (computed is! List) {
      errors.add(ValidationError.error(
        path: '\$.computed',
        message: 'computed must be an array',
      ));
      return computedIds;
    }

    for (var i = 0; i < computed.length; i++) {
      final comp = computed[i];
      final path = '\$.computed[$i]';

      if (comp is! Map<String, dynamic>) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Computed field must be an object',
        ));
        continue;
      }

      // id required
      if (!comp.containsKey('id')) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Missing required field "id"',
        ));
      } else {
        final id = comp['id'];
        if (id is! String) {
          errors.add(ValidationError.error(
            path: '$path.id',
            message: 'id must be a string',
          ));
        } else if (!idPattern.hasMatch(id)) {
          errors.add(ValidationError.error(
            path: '$path.id',
            message: 'id must match pattern: letters/underscore/digits',
          ));
        } else if (computedIds.contains(id)) {
          errors.add(ValidationError.error(
            path: '$path.id',
            message: 'Duplicate computed id "$id"',
          ));
        } else {
          computedIds.add(id);
        }
      }

      // label required
      if (!comp.containsKey('label')) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Missing required field "label"',
        ));
      } else if (comp['label'] is! String || (comp['label'] as String).isEmpty) {
        errors.add(ValidationError.error(
          path: '$path.label',
          message: 'label must be a non-empty string',
        ));
      }

      // type required (currently only "number" supported strictly)
      if (!comp.containsKey('type')) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Missing required field "type"',
        ));
      } else if (comp['type'] != 'number') {
        errors.add(ValidationError.warning(
          path: '$path.type',
          message: 'Only type "number" is fully supported for computed fields',
        ));
      }

      // dependsOn required
      if (!comp.containsKey('dependsOn')) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Missing required field "dependsOn"',
        ));
      } else if (comp['dependsOn'] is! List) {
        errors.add(ValidationError.error(
          path: '$path.dependsOn',
          message: 'dependsOn must be an array of strings',
        ));
      } else {
        final deps = comp['dependsOn'] as List;
        for (var j = 0; j < deps.length; j++) {
          final dep = deps[j];
          if (dep is! String) {
            errors.add(ValidationError.error(
              path: '$path.dependsOn[$j]',
              message: 'Dependency must be a string (field or computed id)',
            ));
          } else if (!fieldIds.contains(dep) && !computedIds.contains(dep)) {
            errors.add(ValidationError.error(
              path: '$path.dependsOn[$j]',
              message: 'Dependency "$dep" does not exist in fields or computed',
              hint: 'Check that the id exists and is defined before this computed field',
            ));
          }
        }
      }

      // expression required
      if (!comp.containsKey('expression')) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Missing required field "expression"',
        ));
      } else if (comp['expression'] is! String || (comp['expression'] as String).isEmpty) {
        errors.add(ValidationError.error(
          path: '$path.expression',
          message: 'expression must be a non-empty string',
        ));
      }
    }

    return computedIds;
  }

  /// Validates global ID uniqueness (fields + computed)
  static void _validateGlobalIdUniqueness(
    Set<String> fieldIds,
    Set<String> computedIds,
    List<ValidationError> errors,
  ) {
    final intersection = fieldIds.intersection(computedIds);
    for (final id in intersection) {
      errors.add(ValidationError.error(
        path: '\$',
        message: 'Duplicate id "$id" found in both fields and computed',
        hint: 'IDs must be globally unique across all fields and computed fields',
      ));
    }
  }

  /// Validates dependency graph for cycles
  static void _validateDependencyGraph(
    Map<String, dynamic> json,
    Set<String> fieldIds,
    Set<String> computedIds,
    List<ValidationError> errors,
  ) {
    try {
      // Try to create a FormDefinition and build dependency graph
      final form = FormDefinition.fromJson(json);
      final graph = DependencyGraph.build(form);

      // Check for cycle issues
      final cycleIssues = graph.issues.where(
        (issue) => issue.severity == GraphIssueSeverity.error &&
            issue.message.contains('Cycle')
      );

      for (final issue in cycleIssues) {
        errors.add(ValidationError.error(
          path: '\$.computed',
          message: issue.message,
          hint: 'Computed fields cannot depend on each other in a circular way',
        ));
      }
    } catch (e) {
      // If we can't build the form, skip graph validation
      // Other validators will catch the specific issues
    }
  }

  /// Validates rules array
  static void _validateRules(
    dynamic rules,
    Set<String> fieldIds,
    List<ValidationError> errors,
  ) {
    if (rules == null) return;

    if (rules is! List) {
      errors.add(ValidationError.error(
        path: '\$.rules',
        message: 'rules must be an array',
      ));
      return;
    }

    final ruleIds = <String>{};

    for (var i = 0; i < rules.length; i++) {
      final rule = rules[i];
      final path = '\$.rules[$i]';

      if (rule is! Map<String, dynamic>) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Rule must be an object',
        ));
        continue;
      }

      // id required
      if (!rule.containsKey('id')) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Missing required field "id"',
        ));
      } else {
        final id = rule['id'];
        if (id is! String || id.isEmpty) {
          errors.add(ValidationError.error(
            path: '$path.id',
            message: 'id must be a non-empty string',
          ));
        } else if (ruleIds.contains(id)) {
          errors.add(ValidationError.error(
            path: '$path.id',
            message: 'Duplicate rule id "$id"',
          ));
        } else {
          ruleIds.add(id);
        }
      }

      // when required
      if (!rule.containsKey('when')) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Missing required field "when"',
        ));
      } else if (rule['when'] is! String || (rule['when'] as String).isEmpty) {
        errors.add(ValidationError.error(
          path: '$path.when',
          message: 'when must be a non-empty string (boolean expression)',
        ));
      }

      // severity required
      if (!rule.containsKey('severity')) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Missing required field "severity"',
        ));
      } else {
        final severity = rule['severity'];
        if (severity is! String || !allowedSeverities.contains(severity)) {
          errors.add(ValidationError.error(
            path: '$path.severity',
            message: 'severity must be one of: ${allowedSeverities.join(", ")}',
          ));
        }
      }

      // message required
      if (!rule.containsKey('message')) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Missing required field "message"',
        ));
      } else if (rule['message'] is! String || (rule['message'] as String).isEmpty) {
        errors.add(ValidationError.error(
          path: '$path.message',
          message: 'message must be a non-empty string',
        ));
      }

      // targetFieldId optional but must exist if provided
      if (rule.containsKey('targetFieldId')) {
        final targetId = rule['targetFieldId'];
        if (targetId is! String) {
          errors.add(ValidationError.error(
            path: '$path.targetFieldId',
            message: 'targetFieldId must be a string',
          ));
        } else if (!fieldIds.contains(targetId)) {
          errors.add(ValidationError.error(
            path: '$path.targetFieldId',
            message: 'targetFieldId "$targetId" does not exist in fields',
          ));
        }
      }
    }
  }

  /// Validates result messages array
  static void _validateResultMessages(
    dynamic resultMessages,
    Set<String> fieldIds,
    Set<String> computedIds,
    List<ValidationError> errors,
  ) {
    if (resultMessages == null) return;

    if (resultMessages is! List) {
      errors.add(ValidationError.error(
        path: '\$.resultMessages',
        message: 'resultMessages must be an array',
      ));
      return;
    }

    final resultIds = <String>{};
    final allIds = {...fieldIds, ...computedIds};

    for (var i = 0; i < resultMessages.length; i++) {
      final result = resultMessages[i];
      final path = '\$.resultMessages[$i]';

      if (result is! Map<String, dynamic>) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Result message must be an object',
        ));
        continue;
      }

      // id required
      if (!result.containsKey('id')) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Missing required field "id"',
        ));
      } else {
        final id = result['id'];
        if (id is! String || id.isEmpty) {
          errors.add(ValidationError.error(
            path: '$path.id',
            message: 'id must be a non-empty string',
          ));
        } else if (resultIds.contains(id)) {
          errors.add(ValidationError.error(
            path: '$path.id',
            message: 'Duplicate result message id "$id"',
          ));
        } else {
          resultIds.add(id);
        }
      }

      // when required
      if (!result.containsKey('when')) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Missing required field "when"',
        ));
      } else if (result['when'] is! String || (result['when'] as String).isEmpty) {
        errors.add(ValidationError.error(
          path: '$path.when',
          message: 'when must be a non-empty string (boolean expression)',
        ));
      }

      // type required
      if (!result.containsKey('type')) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Missing required field "type"',
        ));
      } else {
        final type = result['type'];
        if (type is! String || !allowedResultMessageTypes.contains(type)) {
          errors.add(ValidationError.error(
            path: '$path.type',
            message: 'type must be one of: ${allowedResultMessageTypes.join(", ")}',
          ));
        }
      }

      // message required
      if (!result.containsKey('message')) {
        errors.add(ValidationError.error(
          path: path,
          message: 'Missing required field "message"',
        ));
      } else if (result['message'] is! String || (result['message'] as String).isEmpty) {
        errors.add(ValidationError.error(
          path: '$path.message',
          message: 'message must be a non-empty string',
        ));
      } else {
        // Validate placeholders in message
        _validatePlaceholders(result['message'], allIds, '$path.message', errors);
      }

      // Validate placeholders in title if present
      if (result.containsKey('title') && result['title'] is String) {
        _validatePlaceholders(result['title'], allIds, '$path.title', errors);
      }

      // priority optional but must be int if provided
      if (result.containsKey('priority') && result['priority'] is! int) {
        errors.add(ValidationError.error(
          path: '$path.priority',
          message: 'priority must be an integer',
        ));
      }
    }
  }

  /// Validates placeholders in messages
  static void _validatePlaceholders(
    String message,
    Set<String> allIds,
    String path,
    List<ValidationError> errors,
  ) {
    final placeholderPattern = RegExp(r'\{([a-zA-Z_][a-zA-Z0-9_]*)(?::[^}]+)?\}');
    final matches = placeholderPattern.allMatches(message);

    for (final match in matches) {
      final id = match.group(1)!;
      if (!allIds.contains(id)) {
        errors.add(ValidationError.warning(
          path: path,
          message: 'Placeholder "{$id}" refers to unknown field or computed id',
          hint: 'Ensure "$id" exists in fields or computed',
        ));
      }
    }
  }

  /// Validates all expressions for parseability
  static void _validateExpressions(
    Map<String, dynamic> json,
    List<ValidationError> errors,
  ) {
    // Validate computed expressions
    if (json['computed'] is List) {
      final computed = json['computed'] as List;
      for (var i = 0; i < computed.length; i++) {
        if (computed[i] is Map && computed[i]['expression'] is String) {
          final expr = computed[i]['expression'] as String;
          final path = '\$.computed[$i].expression';
          _tryParseExpression(expr, path, errors);
        }
      }
    }

    // Validate rule expressions
    if (json['rules'] is List) {
      final rules = json['rules'] as List;
      for (var i = 0; i < rules.length; i++) {
        if (rules[i] is Map && rules[i]['when'] is String) {
          final expr = rules[i]['when'] as String;
          final path = '\$.rules[$i].when';
          _tryParseExpression(expr, path, errors);
        }
      }
    }

    // Validate result message expressions
    if (json['resultMessages'] is List) {
      final results = json['resultMessages'] as List;
      for (var i = 0; i < results.length; i++) {
        if (results[i] is Map && results[i]['when'] is String) {
          final expr = results[i]['when'] as String;
          final path = '\$.resultMessages[$i].when';
          _tryParseExpression(expr, path, errors);
        }
      }
    }
  }

  /// Tries to parse an expression and adds error if it fails
  static void _tryParseExpression(
    String expression,
    String path,
    List<ValidationError> errors,
  ) {
    try {
      // Tokenize the expression
      final tokenizer = Tokenizer(expression);
      final tokens = tokenizer.tokenize();
      // Parse the expression
      final parser = Parser(tokens);
      parser.parse();
    } catch (e) {
      errors.add(ValidationError.error(
        path: path,
        message: 'Invalid expression: ${e.toString()}',
        hint: 'Check expression syntax and operators',
      ));
    }
  }
}
