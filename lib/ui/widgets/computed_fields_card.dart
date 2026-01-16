import 'package:flutter/material.dart';
import '../../engine/form_engine.dart';
import '../../models/computed_field.dart';
import 'explain_bottom_sheet.dart';

/// Card displaying computed field results
class ComputedFieldsCard extends StatelessWidget {
  final List<ComputedField> computed;
  final FormEngine engine;

  const ComputedFieldsCard({
    super.key,
    required this.computed,
    required this.engine,
  });

  @override
  Widget build(BuildContext context) {
    if (computed.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.functions,
                  size: 20,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Computed Fields',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Graph issues banner
            if (engine.graphIssues.isNotEmpty &&
                engine.graphIssues.any((issue) => issue.isError)) ...[
              _buildGraphIssuesBanner(context),
              const SizedBox(height: 12),
            ],

            // Computed fields list
            ...computed.map((field) {
              final value = engine.values[field.id];
              final error = engine.computedErrors[field.id];

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildComputedField(
                  context,
                  field,
                  value,
                  error,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildComputedField(
    BuildContext context,
    ComputedField field,
    dynamic value,
    String? error,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: error != null
            ? colorScheme.errorContainer.withValues(alpha: 0.3)
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label and value with explain icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  field.label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (error == null) ...[
                Text(
                  _formatValue(value),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // Show info icon if value is null
                if (value == null) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () {
                      final explain = engine.computedExplains[field.id];
                      if (explain != null) {
                        ExplainBottomSheet.show(context, explain);
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.info_outline,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),

          const SizedBox(height: 4),

          // Expression (small grey text)
          Text(
            field.expression,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontFamily: 'monospace',
            ),
          ),

          // Error chip if present
          if (error != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 16,
                    color: colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      error,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGraphIssuesBanner(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final errorIssues = engine.graphIssues.where((i) => i.isError).toList();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.error_outline,
                color: colorScheme.onErrorContainer,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Dependency Graph Issues',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colorScheme.onErrorContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...errorIssues.map((issue) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• ${issue.message}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onErrorContainer,
                  ),
                ),
              )),
        ],
      ),
    );
  }

  String _formatValue(dynamic value) {
    if (value == null) {
      return '—';
    }
    if (value is num) {
      return value.toString();
    }
    return value.toString();
  }
}
