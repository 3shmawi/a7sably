import '../../models/form_definition.dart';
import '../graph/graph_issue.dart';
import 'explain_models.dart';

/// Builds explainability information for computed fields
class ExplainBuilder {
  /// Builds explain for a computed field
  static ComputedExplain buildComputedExplain({
    required String id,
    required String expression,
    required List<String> dependsOn,
    required Map<String, dynamic> values,
    required Map<String, String?> computedErrors,
    required List<GraphIssue> graphIssues,
  }) {
    // Check if blocked by cycle
    final cycleIssues = graphIssues.where(
      (issue) => issue.severity == GraphIssueSeverity.error && 
                 issue.message.contains(id),
    );
    if (cycleIssues.isNotEmpty) {
      return ComputedExplain(
        id: id,
        status: ComputedStatus.cycleBlocked,
        expression: expression,
      );
    }

    // Check if has evaluation error
    final error = computedErrors[id];
    if (error != null) {
      return ComputedExplain(
        id: id,
        status: ComputedStatus.evalError,
        expression: expression,
        errorMessage: error,
      );
    }

    // Check for missing dependencies
    final missingDeps = <String>[];
    for (final dep in dependsOn) {
      if (!values.containsKey(dep) || values[dep] == null) {
        missingDeps.add(dep);
      }
    }

    if (missingDeps.isNotEmpty) {
      return ComputedExplain(
        id: id,
        status: ComputedStatus.missingDeps,
        expression: expression,
        missingDeps: missingDeps,
      );
    }

    // Computed successfully
    return ComputedExplain(
      id: id,
      status: ComputedStatus.computedOk,
      expression: expression,
    );
  }

  /// Builds explain for all computed fields
  static Map<String, ComputedExplain> buildAllComputedExplains({
    required FormDefinition form,
    required Map<String, dynamic> values,
    required Map<String, String?> computedErrors,
    required List<GraphIssue> graphIssues,
  }) {
    final explains = <String, ComputedExplain>{};

    for (final computed in form.computed) {
      explains[computed.id] = buildComputedExplain(
        id: computed.id,
        expression: computed.expression,
        dependsOn: computed.dependsOn,
        values: values,
        computedErrors: computedErrors,
        graphIssues: graphIssues,
      );
    }

    return explains;
  }
}
