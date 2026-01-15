import 'package:a7sably/models/result_message.dart';

import '../../models/form_definition.dart';
import '../expression/evaluator.dart';
import 'placeholder_interpolator.dart';
import 'result_issue.dart';
import 'result_output.dart';

/// Result of result message evaluation
class ResultEvaluation {
  final List<ResultOutput> outputs;
  final List<ResultIssue> issues;

  ResultEvaluation({
    required this.outputs,
    required this.issues,
  });

  bool get hasOutputs => outputs.isNotEmpty;
  bool get hasIssues => issues.isNotEmpty;

  List<ResultOutput> get successOutputs =>
      outputs.where((o) => o.isSuccess).toList();
  List<ResultOutput> get infoOutputs =>
      outputs.where((o) => o.isInfo).toList();
  List<ResultOutput> get warningOutputs =>
      outputs.where((o) => o.isWarning).toList();
  List<ResultOutput> get errorOutputs =>
      outputs.where((o) => o.isError).toList();
}

/// Engine for evaluating result messages
class ResultEngine {
  /// Evaluates result messages against current values
  /// 
  /// Returns outputs based on settings.resultStrategy:
  /// - firstMatch: only first triggered message
  /// - allMatches: all triggered messages
  static ResultEvaluation evaluate({
    required FormDefinition form,
    required Map<String, dynamic> values,
    bool isBlocked = false,
  }) {
    final outputs = <ResultOutput>[];
    final issues = <ResultIssue>[];

    // Sort messages by priority if present
    final messages = _sortMessagesByPriority(form.resultMessages);

    // Evaluate each message
    for (final message in messages) {
      // Skip if blocked and message doesn't allow showing when blocked
      if (isBlocked && !message.showWhenBlocked) {
        continue;
      }

      try {
        // Evaluate the "when" condition
        final result = ExpressionEvaluator.evaluateBool(message.when, values);

        if (result) {
          // Message triggered - interpolate placeholders
          final interpolation = PlaceholderInterpolator.render(
            message.message,
            values,
            form.settings,
          );

          // Record interpolation issues
          if (interpolation.hasIssues) {
            for (final issue in interpolation.issues) {
              issues.add(ResultIssue(
                messageId: message.id,
                message: issue,
              ));
            }
          }

          // Create output
          outputs.add(ResultOutput(
            id: message.id,
            type: message.type,
            title: message.title,
            rawMessage: message.message,
            renderedMessage: interpolation.rendered,
          ));

          // If firstMatch strategy, stop after first match
          if (form.settings.resultStrategy == 'firstMatch') {
            break;
          }
        }
      } catch (e) {
        // Message evaluation failed
        issues.add(ResultIssue(
          messageId: message.id,
          message: 'Failed to evaluate message: $e',
        ));
      }
    }

    return ResultEvaluation(
      outputs: outputs,
      issues: issues,
    );
  }

  /// Sorts messages by priority (lower number = higher priority)
  /// Then by original order
  static List<ResultMessage> _sortMessagesByPriority(
    List<ResultMessage> messages,
  ) {
    // Create indexed list to preserve original order
    final indexed = messages.asMap().entries.toList();

    // Sort by priority (if present) then by index
    indexed.sort((a, b) {
      final aPriority = a.value.priority;
      final bPriority = b.value.priority;

      // If both have priority, sort by priority
      if (aPriority != null && bPriority != null) {
        final priorityCompare = aPriority.compareTo(bPriority);
        if (priorityCompare != 0) return priorityCompare;
      }

      // If only one has priority, it comes first
      if (aPriority != null && bPriority == null) return -1;
      if (aPriority == null && bPriority != null) return 1;

      // Otherwise preserve original order
      return a.key.compareTo(b.key);
    });

    return indexed.map((e) => e.value).toList();
  }
}
