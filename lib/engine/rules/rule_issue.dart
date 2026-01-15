/// Issue encountered during rule evaluation
class RuleIssue {
  final String ruleId;
  final String message;

  const RuleIssue({
    required this.ruleId,
    required this.message,
  });

  @override
  String toString() {
    return 'RuleIssue [rule: $ruleId]: $message';
  }
}
