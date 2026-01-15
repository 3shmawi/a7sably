/// Model representing a validation/logic rule
class RuleDefinition {
  final String id;
  final String when;
  final String severity;
  final String message;
  final String? targetFieldId;

  const RuleDefinition({
    required this.id,
    required this.when,
    required this.severity,
    required this.message,
    this.targetFieldId,
  });

  factory RuleDefinition.fromJson(Map<String, dynamic> json) {
    if (json['id'] == null || json['id'].toString().isEmpty) {
      throw ArgumentError('Rule "id" is required and cannot be empty');
    }
    if (json['when'] == null || json['when'].toString().isEmpty) {
      throw ArgumentError('Rule "when" condition is required and cannot be empty');
    }

    return RuleDefinition(
      id: json['id'] as String,
      when: json['when'] as String,
      severity: json['severity'] as String? ?? 'error',
      message: json['message'] as String? ?? '',
      targetFieldId: json['targetFieldId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'when': when,
      'severity': severity,
      'message': message,
      if (targetFieldId != null) 'targetFieldId': targetFieldId,
    };
  }
}

