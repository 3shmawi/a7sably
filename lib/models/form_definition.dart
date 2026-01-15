import 'computed_field.dart';
import 'field_definition.dart';
import 'result_message.dart';
import 'rule_definition.dart';

/// Model representing form settings
class FormSettings {
  final String validateOn;
  final int decimalPrecision;
  final String submitButtonText;
  final String resultStrategy;
  final String? currencyCode;

  const FormSettings({
    required this.validateOn,
    required this.decimalPrecision,
    required this.submitButtonText,
    this.resultStrategy = 'firstMatch',
    this.currencyCode,
  });

  factory FormSettings.fromJson(Map<String, dynamic> json) {
    return FormSettings(
      validateOn: json['validateOn'] as String? ?? 'submit',
      decimalPrecision: json['decimalPrecision'] as int? ?? 2,
      submitButtonText: json['submitButtonText'] as String? ?? 'Submit',
      resultStrategy: json['resultStrategy'] as String? ?? 'firstMatch',
      currencyCode: json['currencyCode'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'validateOn': validateOn,
      'decimalPrecision': decimalPrecision,
      'submitButtonText': submitButtonText,
      'resultStrategy': resultStrategy,
      if (currencyCode != null) 'currencyCode': currencyCode,
    };
  }
}

/// Model representing the complete computation specification
class FormDefinition {
  final int schemaVersion;
  final String formId;
  final String title;
  final String description;
  final FormSettings settings;
  final List<FieldDefinition> fields;
  final List<ComputedField> computed;
  final List<RuleDefinition> rules;
  final List<ResultMessage> resultMessages;

  const FormDefinition({
    required this.schemaVersion,
    required this.formId,
    required this.title,
    required this.description,
    required this.settings,
    required this.fields,
    required this.computed,
    required this.rules,
    required this.resultMessages,
  });

  factory FormDefinition.fromJson(Map<String, dynamic> json) {
    // Validate required fields
    if (json['formId'] == null || json['formId'].toString().isEmpty) {
      throw ArgumentError('Form "formId" is required and cannot be empty');
    }
    if (json['title'] == null || json['title'].toString().isEmpty) {
      throw ArgumentError('Form "title" is required and cannot be empty');
    }

    // Parse settings
    final settingsJson = json['settings'] as Map<String, dynamic>?;
    if (settingsJson == null) {
      throw ArgumentError('Form "settings" is required');
    }

    // Parse fields array
    final fieldsJson = json['fields'] as List<dynamic>?;
    if (fieldsJson == null || fieldsJson.isEmpty) {
      throw ArgumentError('Form must have at least one field');
    }

    return FormDefinition(
      schemaVersion: json['schemaVersion'] as int? ?? 1,
      formId: json['formId'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      settings: FormSettings.fromJson(settingsJson),
      fields: fieldsJson
          .map((fieldJson) => FieldDefinition.fromJson(fieldJson as Map<String, dynamic>))
          .toList(),
      computed: (json['computed'] as List<dynamic>?)
              ?.map((computedJson) => ComputedField.fromJson(computedJson as Map<String, dynamic>))
              .toList() ??
          [],
      rules: (json['rules'] as List<dynamic>?)
              ?.map((ruleJson) => RuleDefinition.fromJson(ruleJson as Map<String, dynamic>))
              .toList() ??
          [],
      resultMessages: (json['resultMessages'] as List<dynamic>?)
              ?.map((msgJson) => ResultMessage.fromJson(msgJson as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'schemaVersion': schemaVersion,
      'formId': formId,
      'title': title,
      'description': description,
      'settings': settings.toJson(),
      'fields': fields.map((f) => f.toJson()).toList(),
      'computed': computed.map((c) => c.toJson()).toList(),
      'rules': rules.map((r) => r.toJson()).toList(),
      'resultMessages': resultMessages.map((m) => m.toJson()).toList(),
    };
  }
}
