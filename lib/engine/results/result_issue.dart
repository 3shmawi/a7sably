/// Issue encountered during result message evaluation
class ResultIssue {
  final String messageId;
  final String message;

  const ResultIssue({
    required this.messageId,
    required this.message,
  });

  @override
  String toString() {
    return 'ResultIssue [message: $messageId]: $message';
  }
}
