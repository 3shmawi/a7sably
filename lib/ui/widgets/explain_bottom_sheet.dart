import 'package:flutter/material.dart';
import '../../engine/explain/explain_models.dart';

/// Bottom sheet showing explainability details
class ExplainBottomSheet extends StatelessWidget {
  final ComputedExplain explain;

  const ExplainBottomSheet({
    super.key,
    required this.explain,
  });

  static void show(BuildContext context, ComputedExplain explain) {
    showModalBottomSheet(
      context: context,
      builder: (context) => ExplainBottomSheet(explain: explain),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(
                _getStatusIcon(),
                color: _getStatusColor(colorScheme),
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Computed Field: ${explain.id}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Status
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getStatusColor(colorScheme).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  _getStatusIcon(),
                  color: _getStatusColor(colorScheme),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    explain.friendlyMessage,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: _getStatusColor(colorScheme),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Expression
          Text(
            'Expression:',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              explain.expression,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFamily: 'monospace',
              ),
            ),
          ),

          // Missing dependencies
          if (explain.hasMissingDeps) ...[
            const SizedBox(height: 16),
            Text(
              'Missing Dependencies:',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            ...explain.missingDeps.map((dep) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber,
                        size: 16,
                        color: colorScheme.error,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        dep,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                )),
          ],

          // Error message
          if (explain.hasError) ...[
            const SizedBox(height: 16),
            Text(
              'Error Details:',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                explain.errorMessage!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  IconData _getStatusIcon() {
    switch (explain.status) {
      case ComputedStatus.computedOk:
        return Icons.check_circle;
      case ComputedStatus.missingDeps:
        return Icons.link_off;
      case ComputedStatus.evalError:
        return Icons.error;
      case ComputedStatus.cycleBlocked:
        return Icons.loop;
      case ComputedStatus.hiddenByCondition:
        return Icons.visibility_off;
    }
  }

  Color _getStatusColor(ColorScheme colorScheme) {
    switch (explain.status) {
      case ComputedStatus.computedOk:
        return colorScheme.primary;
      case ComputedStatus.missingDeps:
        return colorScheme.tertiary;
      case ComputedStatus.evalError:
        return colorScheme.error;
      case ComputedStatus.cycleBlocked:
        return colorScheme.error;
      case ComputedStatus.hiddenByCondition:
        return colorScheme.onSurfaceVariant;
    }
  }
}
