/// Model representing UI-related properties for a field
class FieldUI {
  final String? hint;
  final String? keyboard;

  const FieldUI({
    this.hint,
    this.keyboard,
  });

  factory FieldUI.fromJson(Map<String, dynamic> json) {
    return FieldUI(
      hint: json['hint'] as String?,
      keyboard: json['keyboard'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hint': hint,
      'keyboard': keyboard,
    };
  }
}

/// Model representing validation constraints for a field
class FieldConstraints {
  final num? min;
  final num? max;
  final num? step;
  final int? minLength;
  final int? maxLength;
  final String? pattern;

  const FieldConstraints({
    this.min,
    this.max,
    this.step,
    this.minLength,
    this.maxLength,
    this.pattern,
  });

  factory FieldConstraints.fromJson(Map<String, dynamic> json) {
    return FieldConstraints(
      min: json['min'] as num?,
      max: json['max'] as num?,
      step: json['step'] as num?,
      minLength: json['minLength'] as int?,
      maxLength: json['maxLength'] as int?,
      pattern: json['pattern'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'min': min,
      'max': max,
      'step': step,
      'minLength': minLength,
      'maxLength': maxLength,
      'pattern': pattern,
    };
  }
}

/// Represents an option for select/dropdown fields
class FieldOption {
  final String label;
  final dynamic value;

  const FieldOption({
    required this.label,
    required this.value,
  });

  factory FieldOption.fromJson(Map<String, dynamic> json) {
    return FieldOption(
      label: json['label'] as String? ?? '',
      value: json['value'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'value': value,
    };
  }
}

/// Model representing a single input field in the form
class FieldDefinition {
  final String id;
  final String label;
  final String type;
  final bool required;
  final FieldUI? ui;
  final FieldConstraints? constraints;
  final List<FieldOption>? options;

  const FieldDefinition({
    required this.id,
    required this.label,
    required this.type,
    required this.required,
    this.ui,
    this.constraints,
    this.options,
  });

  factory FieldDefinition.fromJson(Map<String, dynamic> json) {
    if (json['id'] == null || json['id'].toString().isEmpty) {
      throw ArgumentError('Field "id" is required and cannot be empty');
    }
    if (json['label'] == null || json['label'].toString().isEmpty) {
      throw ArgumentError('Field "label" is required and cannot be empty');
    }
    if (json['type'] == null || json['type'].toString().isEmpty) {
      throw ArgumentError('Field "type" is required and cannot be empty');
    }

    return FieldDefinition(
      id: json['id'] as String,
      label: json['label'] as String,
      type: json['type'] as String,
      required: json['required'] as bool? ?? false,
      ui: json['ui'] != null ? FieldUI.fromJson(json['ui'] as Map<String, dynamic>) : null,
      constraints: json['constraints'] != null 
          ? FieldConstraints.fromJson(json['constraints'] as Map<String, dynamic>) 
          : null,
      options: json['options'] != null
          ? (json['options'] as List<dynamic>)
              .map((opt) => FieldOption.fromJson(opt as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'type': type,
      'required': required,
      'ui': ui?.toJson(),
      'constraints': constraints?.toJson(),
      'options': options?.map((opt) => opt.toJson()).toList(),
    };
  }
}
