import '../../models/form_definition.dart';
import '../expression/evaluator.dart';
import 'rule_issue.dart';
import 'rule_result.dart';

/// Result of rule evaluation
class RuleEvaluation {
  final List<RuleResult> triggeredRules;
  final List<RuleIssue> issues;

  RuleEvaluation({
    required this.triggeredRules,
    required this.issues,
  });

  List<RuleResult> get errors =>
      triggeredRules.where((r) => r.isError).toList();
  List<RuleResult> get warnings =>
      triggeredRules.where((r) => r.isWarning).toList();
  List<RuleResult> get infos =>
      triggeredRules.where((r) => r.isInfo).toList();

  bool get hasErrors => errors.isNotEmpty;
  bool get hasWarnings => warnings.isNotEmpty;
  bool get hasInfos => infos.isNotEmpty;

  List<RuleResult> get globalRules =>
      triggeredRules.where((r) => r.isGlobal).toList();
  List<RuleResult> get fieldTargetedRules =>
      triggeredRules.where((r) => r.isFieldTargeted).toList();
}

/// Engine for evaluating business rules
class RuleEngine {
  /// Evaluates all rules against current values
  static RuleEvaluation evaluate({
    required FormDefinition form,
    required Map<String, dynamic> values,
  }) {
    final triggeredRules = <RuleResult>[];
    final issues = <RuleIssue>[];

    // Evaluate each rule in order
    for (final rule in form.rules) {
      try {
        // Evaluate the "when" condition
        final result = ExpressionEvaluator.evaluateBool(rule.when, values);

        if (result) {
          // Rule triggered
          triggeredRules.add(RuleResult(
            id: rule.id,
            severity: rule.severity,
            message: rule.message,
            targetFieldId: rule.targetFieldId,
          ));
        }
      } catch (e) {
        // Rule evaluation failed
        issues.add(RuleIssue(
          ruleId: rule.id,
          message: 'Failed to evaluate rule: $e',
        ));
      }
    }

    return RuleEvaluation(
      triggeredRules: triggeredRules,
      issues: issues,
    );
  }
}
