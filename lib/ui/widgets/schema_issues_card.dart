import 'package:flutter/material.dart';
import '../../models/schema_issue.dart';

/// Card displaying schema validation issues
class SchemaIssuesCard extends StatelessWidget {
  final List<SchemaIssue> issues;

  const SchemaIssuesCard({
    super.key,
    required this.issues,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final errors = issues.where((i) => i.isError).toList();
    final warnings = issues.where((i) => i.isWarning).toList();

    return Card(
      color: colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.error_outline,
                  color: colorScheme.onErrorContainer,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Schema Validation Issues',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colorScheme.onErrorContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Text(
              'The form definition has validation errors and cannot be rendered. '
              'Please fix the following issues:',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onErrorContainer,
              ),
            ),

            const SizedBox(height: 16),

            // Errors
            if (errors.isNotEmpty) ...[
              Text(
                'ERRORS (${errors.length})',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...errors.map((issue) => _buildIssueItem(context, issue)),
            ],

            // Warnings
            if (warnings.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'WARNINGS (${warnings.length})',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onErrorContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...warnings.map((issue) => _buildIssueItem(context, issue)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIssueItem(BuildContext context, SchemaIssue issue) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            issue.isError ? Icons.cancel : Icons.warning,
            size: 20,
            color: issue.isError ? colorScheme.error : colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  issue.message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onErrorContainer,
                  ),
                ),
                if (issue.fieldId != null)
                  Text(
                    'Field: ${issue.fieldId}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onErrorContainer.withValues(alpha: 0.7),
                      fontFamily: 'monospace',
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
