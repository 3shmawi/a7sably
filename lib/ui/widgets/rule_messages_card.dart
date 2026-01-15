import 'package:flutter/material.dart';
import '../../engine/rules/rule_result.dart';
import '../../engine/rules/rule_issue.dart';

/// Card displaying triggered rule messages
class RuleMessagesCard extends StatelessWidget {
  final List<RuleResult> rules;
  final List<RuleIssue> issues;

  const RuleMessagesCard({
    super.key,
    required this.rules,
    required this.issues,
  });

  @override
  Widget build(BuildContext context) {
    if (rules.isEmpty && issues.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        // Show rule evaluation issues if any
        if (issues.isNotEmpty) _buildIssuesBanner(context),
        if (issues.isNotEmpty && rules.isNotEmpty) const SizedBox(height: 12),
        
        // Show triggered rules by severity
        if (rules.where((r) => r.isError).isNotEmpty)
          _buildRuleSection(
            context,
            'Errors',
            rules.where((r) => r.isError).toList(),
            Icons.error,
            isError: true,
          ),
        if (rules.where((r) => r.isWarning).isNotEmpty) ...[
          if (rules.where((r) => r.isError).isNotEmpty) const SizedBox(height: 12),
          _buildRuleSection(
            context,
            'Warnings',
            rules.where((r) => r.isWarning).toList(),
            Icons.warning,
            isWarning: true,
          ),
        ],
        if (rules.where((r) => r.isInfo).isNotEmpty) ...[
          if (rules.where((r) => r.isError || r.isWarning).isNotEmpty)
            const SizedBox(height: 12),
          _buildRuleSection(
            context,
            'Information',
            rules.where((r) => r.isInfo).toList(),
            Icons.info,
            isInfo: true,
          ),
        ],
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
                'Some rules could not be evaluated',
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

  Widget _buildRuleSection(
    BuildContext context,
    String title,
    List<RuleResult> rules,
    IconData icon, {
    bool isError = false,
    bool isWarning = false,
    bool isInfo = false,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Color backgroundColor;
    Color textColor;

    if (isError) {
      backgroundColor = colorScheme.errorContainer;
      textColor = colorScheme.onErrorContainer;
    } else if (isWarning) {
      backgroundColor = colorScheme.tertiaryContainer;
      textColor = colorScheme.onTertiaryContainer;
    } else {
      backgroundColor = colorScheme.primaryContainer;
      textColor = colorScheme.onPrimaryContainer;
    }

    return Card(
      color: backgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(icon, size: 20, color: textColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Rule messages
            ...rules.map((rule) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '• ',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: textColor,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          rule.message,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
