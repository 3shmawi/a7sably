import '../models/form_definition.dart';
import 'expression/evaluator.dart';

/// Result of computation
class ComputationResult {
  final Map<String, dynamic> values;
  final Map<String, String?> errors;

  ComputationResult({
    required this.values,
    required this.errors,
  });
}

/// Pure logic for recomputing computed fields in topological order
class ComputedRecalculator {
  /// Recomputes specified computed fields in topological order
  ///
  /// [form] - The form definition
  /// [topoOrder] - Topological order of all computed fields
  /// [targets] - Subset of computed IDs to recompute
  /// [values] - Current values map (will be mutated)
  /// [decimalPrecision] - Decimal precision for number results
  ///
  /// Returns updated values and errors
  static ComputationResult recompute({
    required FormDefinition form,
    required List<String> topoOrder,
    required Set<String> targets,
    required Map<String, dynamic> values,
    required int decimalPrecision,
  }) {
    final errors = <String, String?>{};

    // Create lookup map for computed fields
    final computedMap = <String, dynamic>{};
    for (final computed in form.computed) {
      computedMap[computed.id] = computed;
    }

    // Process in topological order
    for (final computedId in topoOrder) {
      // Skip if not in targets
      if (!targets.contains(computedId)) {
        continue;
      }

      final computed = computedMap[computedId];
      if (computed == null) continue;

      try {
        // Check if all dependencies are available
        bool anyDepNull = false;
        for (final depId in computed.dependsOn) {
          if (!values.containsKey(depId) || values[depId] == null) {
            anyDepNull = true;
            break;
          }
        }

        if (anyDepNull) {
          // Dependencies are null, result is null (not an error)
          values[computedId] = null;
          errors[computedId] = null;
          continue;
        }

        // Evaluate expression
        final result = ExpressionEvaluator.evaluateSafe(
          computed.expression,
          values,
        );

        if (result['error'] != null) {
          errors[computedId] = result['error'] as String;
          values[computedId] = null;
        } else {
          var value = result['value'];

          // Apply decimal precision if type is number
          if (computed.type == 'number' && value != null) {
            value = double.parse(value.toStringAsFixed(decimalPrecision));
          }

          values[computedId] = value;
          errors[computedId] = null;
        }
      } catch (e) {
        errors[computedId] = 'Computation failed: $e';
        values[computedId] = null;
      }
    }

    return ComputationResult(
      values: values,
      errors: errors,
    );
  }
}
