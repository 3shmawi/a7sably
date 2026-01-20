/// Summary of a calculator run session
class RunSessionSummary {
  final String id;
  final String calculatorId;
  final DateTime createdAt;
  final Map<String, dynamic> inputValues;
  final Map<String, dynamic> computedValues;
  final List<dynamic> ruleResults;
  final List<dynamic> resultOutputs;
  final String outcome; // 'success', 'blocked', 'invalid'

  const RunSessionSummary({
    required this.id,
    required this.calculatorId,
    required this.createdAt,
    required this.inputValues,
    required this.computedValues,
    required this.ruleResults,
    required this.resultOutputs,
    required this.outcome,
  });
}
