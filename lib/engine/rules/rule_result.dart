/// Result of a triggered rule
class RuleResult {
  final String id;
  final String severity;
  final String message;
  final String? targetFieldId;

  const RuleResult({
    required this.id,
    required this.severity,
    required this.message,
    this.targetFieldId,
  });

  bool get isError => severity == 'error';
  bool get isWarning => severity == 'warning';
  bool get isInfo => severity == 'info';
  bool get isGlobal => targetFieldId == null;
  bool get isFieldTargeted => targetFieldId != null;

  @override
  String toString() {
    final target = targetFieldId != null ? ' [field: $targetFieldId]' : '';
    return 'RuleResult($severity$target): $message';
  }
}
