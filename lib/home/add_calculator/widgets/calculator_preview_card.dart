import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Preview card showing calculator metadata when validation passes
class CalculatorPreviewCard extends StatelessWidget {
  final Map<String, dynamic> json;

  const CalculatorPreviewCard({
    super.key,
    required this.json,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final title = json['title'] as String? ?? 'Untitled';
    final description = json['description'] as String? ?? '';
    final fields = json['fields'] as List? ?? [];
    final computed = json['computed'] as List? ?? [];
    final rules = json['rules'] as List? ?? [];
    final resultMessages = json['resultMessages'] as List? ?? [];

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.preview,
                  size: 20,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Preview',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Stats
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _buildStatChip(
                  context,
                  '${fields.length} Fields',
                  Icons.input,
                  colorScheme.primaryContainer,
                ),
                if (computed.isNotEmpty)
                  _buildStatChip(
                    context,
                    '${computed.length} Computed',
                    Icons.functions,
                    colorScheme.secondaryContainer,
                  ),
                if (rules.isNotEmpty)
                  _buildStatChip(
                    context,
                    '${rules.length} Rules',
                    Icons.rule,
                    colorScheme.tertiaryContainer,
                  ),
                if (resultMessages.isNotEmpty)
                  _buildStatChip(
                    context,
                    '${resultMessages.length} Results',
                    Icons.message,
                    Colors.green.withValues(alpha: 0.2),
                  ),
              ],
            ),

            if (fields.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              Text(
                'Fields Preview',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              ...fields.take(3).map((field) {
                if (field is! Map) return const SizedBox.shrink();
                final label = field['label'] as String? ?? 'Unknown';
                final type = field['type'] as String? ?? 'unknown';
                final required = field['required'] as bool? ?? false;
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(
                        _getFieldIcon(type),
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          label,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      if (required)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Required',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onErrorContainer,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      Text(
                        type,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                );
              }),
              if (fields.length > 3)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '+ ${fields.length - 3} more fields',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildStatChip(
    BuildContext context,
    String label,
    IconData icon,
    Color backgroundColor,
  ) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      backgroundColor: backgroundColor,
      labelStyle: const TextStyle(fontSize: 12),
    );
  }

  IconData _getFieldIcon(String type) {
    switch (type) {
      case 'number':
        return Icons.numbers;
      case 'text':
        return Icons.text_fields;
      case 'email':
        return Icons.email;
      case 'phone':
        return Icons.phone;
      case 'date':
        return Icons.calendar_today;
      case 'dropdown':
        return Icons.arrow_drop_down_circle;
      case 'checkbox':
        return Icons.check_box;
      default:
        return Icons.input;
    }
  }
}
