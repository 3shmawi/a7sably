/// Model representing a conditional result message
class ResultMessage {
  final String id;
  final String when;
  final String type;
  final String message;

  const ResultMessage({
    required this.id,
    required this.when,
    required this.type,
    required this.message,
  });

  factory ResultMessage.fromJson(Map<String, dynamic> json) {
    if (json['id'] == null || json['id'].toString().isEmpty) {
      throw ArgumentError('Result message "id" is required and cannot be empty');
    }

    return ResultMessage(
      id: json['id'] as String,
      when: json['when'] as String? ?? '',
      type: json['type'] as String? ?? 'info',
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'when': when,
      'type': type,
      'message': message,
    };
  }
}
