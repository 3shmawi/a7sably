import '../models/form_definition.dart';
import '../models/schema_issue.dart';

/// Validates form schema and returns list of issues
class FormSchemaValidator {
  FormSchemaValidator._();

  /// Validates a form definition and returns list of schema issues
  static List<SchemaIssue> validate(FormDefinition form) {
    final issues = <SchemaIssue>[];

    // Validate schema version (if we want to enforce specific versions)
    if (form.schemaVersion < 1) {
      issues.add(const SchemaIssue(
        severity: IssueSeverity.warning,
        message: 'Schema version is less than 1, may not be supported',
      ));
    }

    // Validate formId and title are non-empty
    if (form.formId.trim().isEmpty) {
      issues.add(const SchemaIssue(
        severity: IssueSeverity.error,
        message: 'Form ID cannot be empty',
      ));
    }

    if (form.title.trim().isEmpty) {
      issues.add(const SchemaIssue(
        severity: IssueSeverity.error,
        message: 'Form title cannot be empty',
      ));
    }

    // Validate fields not empty
    if (form.fields.isEmpty) {
      issues.add(const SchemaIssue(
        severity: IssueSeverity.error,
        message: 'Form must have at least one field',
      ));
    }

    // Check for duplicate field IDs
    final fieldIds = <String>{};
    for (final field in form.fields) {
      if (fieldIds.contains(field.id)) {
        issues.add(SchemaIssue(
          severity: IssueSeverity.error,
          message: 'Duplicate field ID: ${field.id}',
          fieldId: field.id,
        ));
      }
      fieldIds.add(field.id);
    }

    // Collect all valid IDs (fields + computed)
    final allIds = <String>{...fieldIds};
    
    // Check computed field IDs don't overlap with field IDs
    for (final computed in form.computed) {
      if (fieldIds.contains(computed.id)) {
        issues.add(SchemaIssue(
          severity: IssueSeverity.error,
          message: 'Computed field ID "${computed.id}" conflicts with an input field ID',
          fieldId: computed.id,
        ));
      }
      allIds.add(computed.id);
    }

    // Check computed.dependsOn references exist
    for (final computed in form.computed) {
      for (final depId in computed.dependsOn) {
        if (!allIds.contains(depId)) {
          issues.add(SchemaIssue(
            severity: IssueSeverity.error,
            message: 'Computed field "${computed.id}" depends on non-existent field "$depId"',
            fieldId: computed.id,
          ));
        }
      }
    }

    // Validate rules have non-empty IDs and when conditions
    for (final rule in form.rules) {
      if (rule.id.trim().isEmpty) {
        issues.add(const SchemaIssue(
          severity: IssueSeverity.error,
          message: 'Rule must have a non-empty ID',
        ));
      }
      if (rule.when.trim().isEmpty) {
        issues.add(SchemaIssue(
          severity: IssueSeverity.error,
          message: 'Rule "${rule.id}" must have a non-empty "when" condition',
        ));
      }
    }

    // Validate result messages have non-empty IDs and when conditions
    for (final message in form.resultMessages) {
      if (message.id.trim().isEmpty) {
        issues.add(const SchemaIssue(
          severity: IssueSeverity.error,
          message: 'Result message must have a non-empty ID',
        ));
      }
      if (message.when.trim().isEmpty) {
        issues.add(SchemaIssue(
          severity: IssueSeverity.error,
          message: 'Result message "${message.id}" must have a non-empty "when" condition',
        ));
      }
    }

    return issues;
  }

  /// Returns true if there are any error-level issues
  static bool hasErrors(List<SchemaIssue> issues) {
    return issues.any((issue) => issue.isError);
  }

  /// Returns only error-level issues
  static List<SchemaIssue> getErrors(List<SchemaIssue> issues) {
    return issues.where((issue) => issue.isError).toList();
  }

  /// Returns only warning-level issues
  static List<SchemaIssue> getWarnings(List<SchemaIssue> issues) {
    return issues.where((issue) => issue.isWarning).toList();
  }
}
