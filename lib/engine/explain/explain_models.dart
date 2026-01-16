/// Status of computed field evaluation
enum ComputedStatus {
  computedOk,
  missingDeps,
  evalError,
  cycleBlocked,
  hiddenByCondition,
}

/// Explanation for why a computed field has its current value
class ComputedExplain {
  final String id;
  final ComputedStatus status;
  final List<String> missingDeps;
  final String? errorMessage;
  final String expression;

  const ComputedExplain({
    required this.id,
    required this.status,
    this.missingDeps = const [],
    this.errorMessage,
    required this.expression,
  });

  bool get isOk => status == ComputedStatus.computedOk;
  bool get hasMissingDeps => missingDeps.isNotEmpty;
  bool get hasError => errorMessage != null;

  String get friendlyMessage {
    switch (status) {
      case ComputedStatus.computedOk:
        return 'Computed successfully';
      case ComputedStatus.missingDeps:
        return 'Missing dependencies: ${missingDeps.join(", ")}';
      case ComputedStatus.evalError:
        return 'Evaluation error: ${errorMessage ?? "unknown"}';
      case ComputedStatus.cycleBlocked:
        return 'Blocked by dependency cycle';
      case ComputedStatus.hiddenByCondition:
        return 'Hidden by conditional expression';
    }
  }
}

/// Explanation for rule evaluation
class RuleExplain {
  final String id;
  final bool evaluated;
  final bool triggered;
  final String? errorMessage;
  final String whenExpression;

  const RuleExplain({
    required this.id,
    required this.evaluated,
    this.triggered = false,
    this.errorMessage,
    required this.whenExpression,
  });

  bool get hasError => errorMessage != null;

  String get friendlyMessage {
    if (!evaluated) {
      return 'Could not evaluate: ${errorMessage ?? "unknown error"}';
    }
    if (triggered) {
      return 'Rule triggered';
    }
    return 'Rule did not trigger';
  }
}

/// Explanation for result message evaluation
class ResultExplain {
  final String id;
  final bool evaluated;
  final bool triggered;
  final String? errorMessage;
  final String whenExpression;

  const ResultExplain({
    required this.id,
    required this.evaluated,
    this.triggered = false,
    this.errorMessage,
    required this.whenExpression,
  });

  bool get hasError => errorMessage != null;

  String get friendlyMessage {
    if (!evaluated) {
      return 'Could not evaluate: ${errorMessage ?? "unknown error"}';
    }
    if (triggered) {
      return 'Message triggered';
    }
    return 'Message did not trigger';
  }
}
