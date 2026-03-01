import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../data/models/run_session_summary.dart';
import '../db/database_provider.dart';
import 'widgets/key_value_section.dart';
import 'widgets/outcome_badge.dart';

/// Screen showing detailed information about a specific run session
class RunDetailsScreen extends StatelessWidget {
  final String runId;

  const RunDetailsScreen({
    super.key,
    required this.runId,
  });

  @override
  Widget build(BuildContext context) {
    final repository = DatabaseProvider().repository;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Run Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete',
            onPressed: () => _confirmDelete(context, repository),
          ),
        ],
      ),
      body: FutureBuilder<RunSessionSummary?>(
        future: repository.getRunById(runId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Run not found',
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            );
          }

          final session = snapshot.data!;
          final dateFormat = DateFormat('MMM d, yyyy • HH:mm');

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header card
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            OutcomeBadge(outcome: session.outcome),
                            const Spacer(),
                            Icon(
                              Icons.schedule,
                              size: 16,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              dateFormat.format(session.createdAt),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn(duration: 200.ms),

                // Result messages section
                if (session.resultOutputs.isNotEmpty)
                  _buildResultMessagesSection(
                    context,
                    session.resultOutputs,
                  ).animate().fadeIn(duration: 300.ms, delay: 100.ms),

                // Triggered rules section
                if (session.ruleResults.isNotEmpty)
                  _buildRulesSection(
                    context,
                    session.ruleResults,
                  ).animate().fadeIn(duration: 300.ms, delay: 200.ms),

                // Inputs section
                KeyValueSection(
                  title: 'Inputs',
                  icon: Icons.input,
                  data: session.inputValues,
                ).animate().fadeIn(duration: 300.ms, delay: 300.ms),

                // Computed values section
                if (session.computedValues.isNotEmpty)
                  KeyValueSection(
                    title: 'Computed Values',
                    icon: Icons.functions,
                    data: session.computedValues,
                  ).animate().fadeIn(duration: 300.ms, delay: 400.ms),

                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildResultMessagesSection(
    BuildContext context,
    List<dynamic> resultOutputs,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.message,
                  size: 20,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Result Messages',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...resultOutputs.map((output) {
              if (output is Map) {
                final message = output['message']?.toString() ?? '';
                final type = output['type']?.toString() ?? 'info';
                final severity = output['severity']?.toString() ?? 'info';

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getMessageColor(severity, colorScheme)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _getMessageColor(severity, colorScheme)
                          .withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _getMessageIcon(severity),
                        size: 20,
                        color: _getMessageColor(severity, colorScheme),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (type != 'info')
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  type.toUpperCase(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: _getMessageColor(severity, colorScheme),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            SelectableText(
                              message,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRulesSection(BuildContext context, List<dynamic> ruleResults) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.rule,
                  size: 20,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Triggered Rules',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...ruleResults.map((rule) {
              if (rule is Map) {
                final ruleId = rule['ruleId']?.toString() ?? '';
                final passed = rule['passed'] == true;
                final message = rule['message']?.toString() ?? '';

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (passed ? Colors.green : Colors.orange)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        passed ? Icons.check_circle : Icons.warning,
                        size: 20,
                        color: passed ? Colors.green : Colors.orange,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ruleId,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (message.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              SelectableText(
                                message,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      ),
    );
  }

  Color _getMessageColor(String severity, ColorScheme colorScheme) {
    switch (severity.toLowerCase()) {
      case 'error':
        return Colors.red;
      case 'warning':
        return Colors.orange;
      case 'success':
        return Colors.green;
      default:
        return colorScheme.primary;
    }
  }

  IconData _getMessageIcon(String severity) {
    switch (severity.toLowerCase()) {
      case 'error':
        return Icons.error;
      case 'warning':
        return Icons.warning;
      case 'success':
        return Icons.check_circle;
      default:
        return Icons.info;
    }
  }

  void _confirmDelete(BuildContext context, repository) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Run'),
          content: const Text('Are you sure you want to delete this run?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context); // Close dialog
                await repository.deleteRun(runId);
                if (context.mounted) {
                  Navigator.pop(context); // Go back to history screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Run deleted')),
                  );
                }
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
