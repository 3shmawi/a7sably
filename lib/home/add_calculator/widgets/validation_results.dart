import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../engine/validation/validation_error.dart';

/// Displays validation results with errors, warnings, or success
class ValidationResults extends StatelessWidget {
  final ValidationReport? report;
  final String? jsonParseError;
  final DateTime? lastValidated;

  const ValidationResults({
    super.key,
    this.report,
    this.jsonParseError,
    this.lastValidated,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Show nothing if no validation yet
    if (report == null && jsonParseError == null) {
      return const SizedBox.shrink();
    }

    // JSON parse error
    if (jsonParseError != null) {
      return Card(
        color: colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: colorScheme.error,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Invalid JSON',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SelectableText(
                jsonParseError!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onErrorContainer,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),
      ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1, end: 0);
    }

    // Schema validation results
    if (report != null) {
      if (report!.isValid) {
        return _buildSuccessCard(context, theme, colorScheme);
      } else {
        return _buildErrorsList(context, theme, colorScheme);
      }
    }

    return const SizedBox.shrink();
  }

  Widget _buildSuccessCard(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    return Card(
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  '✅ Valid Calculator Definition',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (report!.stats.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _buildStatChip(
                    context,
                    '${report!.stats['fields'] ?? 0} Fields',
                    Icons.input,
                  ),
                  if ((report!.stats['computed'] ?? 0) > 0)
                    _buildStatChip(
                      context,
                      '${report!.stats['computed']} Computed',
                      Icons.functions,
                    ),
                  if ((report!.stats['rules'] ?? 0) > 0)
                    _buildStatChip(
                      context,
                      '${report!.stats['rules']} Rules',
                      Icons.rule,
                    ),
                  if ((report!.stats['resultMessages'] ?? 0) > 0)
                    _buildStatChip(
                      context,
                      '${report!.stats['resultMessages']} Results',
                      Icons.message,
                    ),
                ],
              ),
            ],
            if (report!.warnings.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                '${report!.warnings.length} warning(s)',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                ),
              ),
            ],
            if (lastValidated != null) ...[
              const SizedBox(height: 8),
              Text(
                'Validated: ${_formatTime(lastValidated!)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onPrimaryContainer.withValues(alpha: 0.6),
                ),
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1, end: 0);
  }

  Widget _buildStatChip(BuildContext context, String label, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(icon, size: 16, color: colorScheme.onPrimaryContainer),
      label: Text(label),
      backgroundColor: colorScheme.primary.withValues(alpha: 0.2),
      labelStyle: TextStyle(
        fontSize: 12,
        color: colorScheme.onPrimaryContainer,
      ),
    );
  }

  Widget _buildErrorsList(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: colorScheme.error,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Validation Issues (${report!.errorIssues.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: report!.errors.length,
              separatorBuilder: (_, __) => const Divider(height: 24),
              itemBuilder: (context, index) {
                final error = report!.errors[index];
                return _buildErrorItem(context, theme, colorScheme, error);
              },
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1, end: 0);
  }

  Widget _buildErrorItem(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    ValidationError error,
  ) {
    final isError = error.severity.isError;
    final icon = isError
        ? Icons.error
        : error.severity.isWarning
            ? Icons.warning
            : Icons.info;
    final color = isError
        ? colorScheme.error
        : error.severity.isWarning
            ? Colors.orange
            : colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    error.message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    error.path,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (error.hint != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '💡 ${error.hint}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    
    if (diff.inSeconds < 60) {
      return 'just now';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else {
      return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
    }
  }
}
