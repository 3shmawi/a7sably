/// Summary of a calculator for display in the home screen
class CalculatorSummary {
  final String id;
  final String title;
  final String description;
  final String icon; // emoji or icon name
  final bool isFavorite;
  final bool isDefault; // only ONE calculator can be default
  final String jsonAssetPath;
  final DateTime createdAt;
  final DateTime lastUsedAt;
  final String version;
  final String status; // 'draft' or 'published'

  const CalculatorSummary({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.isFavorite,
    this.isDefault = false,
    required this.jsonAssetPath,
    required this.createdAt,
    required this.lastUsedAt,
    required this.version,
    required this.status,
  });

  CalculatorSummary copyWith({
    String? id,
    String? title,
    String? description,
    String? icon,
    bool? isFavorite,
    bool? isDefault,
    String? jsonAssetPath,
    DateTime? createdAt,
    DateTime? lastUsedAt,
    String? version,
    String? status,
  }) {
    return CalculatorSummary(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      isFavorite: isFavorite ?? this.isFavorite,
      isDefault: isDefault ?? this.isDefault,
      jsonAssetPath: jsonAssetPath ?? this.jsonAssetPath,
      createdAt: createdAt ?? this.createdAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      version: version ?? this.version,
      status: status ?? this.status,
    );
  }

  /// Get relative time string (e.g., "2h ago", "Yesterday")
  String get relativeTime {
    final now = DateTime.now();
    final difference = now.difference(lastUsedAt);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '${weeks}w ago';
    } else {
      final months = (difference.inDays / 30).floor();
      return '${months}mo ago';
    }
  }
}
