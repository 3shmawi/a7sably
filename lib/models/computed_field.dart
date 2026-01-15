/// Model representing a computed/calculated field
class ComputedField {
  final String id;
  final String label;
  final String type;
  final List<String> dependsOn;
  final String expression;
  final Map<String, dynamic>? ui;

  const ComputedField({
    required this.id,
    required this.label,
    required this.type,
    required this.dependsOn,
    required this.expression,
    this.ui,
  });

  factory ComputedField.fromJson(Map<String, dynamic> json) {
    if (json['id'] == null || json['id'].toString().isEmpty) {
      throw ArgumentError('Computed field "id" is required and cannot be empty');
    }
    if (json['expression'] == null || json['expression'].toString().isEmpty) {
      throw ArgumentError('Computed field "expression" is required and cannot be empty');
    }

    return ComputedField(
      id: json['id'] as String,
      label: json['label'] as String? ?? '',
      type: json['type'] as String? ?? 'number',
      dependsOn: (json['dependsOn'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      expression: json['expression'] as String,
      ui: json['ui'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'type': type,
      'dependsOn': dependsOn,
      'expression': expression,
      'ui': ui,
    };
  }
}
