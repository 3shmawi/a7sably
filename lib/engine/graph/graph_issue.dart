/// Severity level for graph issues
enum GraphIssueSeverity {
  error,
  warning,
}

/// Issue found in the dependency graph
class GraphIssue {
  final GraphIssueSeverity severity;
  final String message;
  final List<String>? affectedNodes;

  const GraphIssue({
    required this.severity,
    required this.message,
    this.affectedNodes,
  });

  bool get isError => severity == GraphIssueSeverity.error;
  bool get isWarning => severity == GraphIssueSeverity.warning;

  @override
  String toString() {
    final prefix = isError ? 'ERROR' : 'WARNING';
    final nodes = affectedNodes != null ? ' [${affectedNodes!.join(", ")}]' : '';
    return '$prefix$nodes: $message';
  }
}
