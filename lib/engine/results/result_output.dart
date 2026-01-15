/// A rendered result message ready for display
class ResultOutput {
  final String id;
  final String type;
  final String? title;
  final String rawMessage;
  final String renderedMessage;

  const ResultOutput({
    required this.id,
    required this.type,
    this.title,
    required this.rawMessage,
    required this.renderedMessage,
  });

  bool get isSuccess => type == 'success';
  bool get isInfo => type == 'info';
  bool get isWarning => type == 'warning';
  bool get isError => type == 'error';

  @override
  String toString() {
    final titlePart = title != null ? ' "$title"' : '';
    return 'ResultOutput($type$titlePart): $renderedMessage';
  }
}
