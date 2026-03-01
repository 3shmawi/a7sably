import 'package:flutter/material.dart';
import '../../engine/results/result_output.dart';
import '../../engine/results/result_issue.dart';
import '../../utils/text_direction_helper.dart';

/// Card displaying result messages
class ResultsCard extends StatelessWidget {
  final List<ResultOutput> results;
  final List<ResultIssue> issues;

  const ResultsCard({
    super.key,
    required this.results,
    required this.issues,
  });

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty && issues.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        // Show result evaluation issues if any (dev mode)
        if (issues.isNotEmpty) _buildIssuesBanner(context),
        if (issues.isNotEmpty && results.isNotEmpty) const SizedBox(height: 12),
        
        // Show result outputs
        ...results.map((result) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildResultCard(context, result),
            )),
      ],
    );
  }

  Widget _buildIssuesBanner(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      color: colorScheme.errorContainer.withValues(alpha: 0.3),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              Icons.bug_report,
              color: colorScheme.onErrorContainer,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Some result messages could not be evaluated',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(BuildContext context, ResultOutput result) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Determine colors and icon based on type
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (result.type) {
      case 'success':
        backgroundColor = colorScheme.primaryContainer;
        textColor = colorScheme.onPrimaryContainer;
        icon = Icons.check_circle;
        break;
      case 'info':
        backgroundColor = colorScheme.secondaryContainer;
        textColor = colorScheme.onSecondaryContainer;
        icon = Icons.info;
        break;
      case 'warning':
        backgroundColor = colorScheme.tertiaryContainer;
        textColor = colorScheme.onTertiaryContainer;
        icon = Icons.warning;
        break;
      case 'error':
        backgroundColor = colorScheme.errorContainer;
        textColor = colorScheme.onErrorContainer;
        icon = Icons.error;
        break;
      default:
        backgroundColor = colorScheme.surfaceContainerHighest;
        textColor = colorScheme.onSurface;
        icon = Icons.message;
    }

    return Card(
      color: backgroundColor,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: textColor, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title (if present)
                  if (result.title != null) ...[
                    Text(
                      result.title!,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                      ),
                      textDirection: TextDirectionHelper.getTextDirection(result.title),
                    ),
                    const SizedBox(height: 4),
                  ],
                  
                  // Rendered message
                  Text(
                    result.renderedMessage,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: textColor,
                    ),
                    textDirection: TextDirectionHelper.getTextDirection(result.renderedMessage),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
