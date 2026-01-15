/// Model representing a conditional result message
class ResultMessage {
  final String id;
  final String when;
  final String type;
  final String? title;
  final String message;
  final int? priority;
  final bool showWhenBlocked;

  const ResultMessage({
    required this.id,
    required this.when,
    required this.type,
    this.title,
    required this.message,
    this.priority,
    this.showWhenBlocked = false,
  });

  factory ResultMessage.fromJson(Map<String, dynamic> json) {
    if (json['id'] == null || json['id'].toString().isEmpty) {
      throw ArgumentError('Result message "id" is required and cannot be empty');
    }

    return ResultMessage(
      id: json['id'] as String,
      when: json['when'] as String? ?? '',
      type: json['type'] as String? ?? 'info',
      title: json['title'] as String?,
      message: json['message'] as String? ?? '',
      priority: json['priority'] as int?,
      showWhenBlocked: json['showWhenBlocked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'when': when,
      'type': type,
      if (title != null) 'title': title,
      'message': message,
      if (priority != null) 'priority': priority,
      if (showWhenBlocked) 'showWhenBlocked': showWhenBlocked,
    };
  }
}

