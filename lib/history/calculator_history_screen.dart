import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../data/models/run_session_summary.dart';
import '../db/database_provider.dart';
import 'run_details_screen.dart';
import 'run_summary_helper.dart';
import 'widgets/run_history_tile.dart';

/// Screen showing run history for a specific calculator
class CalculatorHistoryScreen extends StatelessWidget {
  final String calculatorId;
  final String calculatorTitle;

  const CalculatorHistoryScreen({
    super.key,
    required this.calculatorId,
    required this.calculatorTitle,
  });

  @override
  Widget build(BuildContext context) {
    final repository = DatabaseProvider().repository;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('History'),
            Text(
              calculatorTitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear all history',
            onPressed: () => _confirmClearAll(context, repository),
          ),
        ],
      ),
      body: StreamBuilder<List<RunSessionSummary>>(
        stream: repository.watchRunsForCalculator(calculatorId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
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
                    'Error loading history',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final sessions = snapshot.data ?? [];

          if (sessions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 64,
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No runs yet',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Run this calculator to see history here',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ).animate().fadeIn(duration: 300.ms),
            );
          }

          // Group sessions by date
          final grouped = _groupByDate(sessions);

          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            itemCount: grouped.length,
            itemBuilder: (context, index) {
              final group = grouped[index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      group.header,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // Sessions in this group
                  ...group.sessions.map((session) {
                    return RunHistoryTile(
                      session: session,
                      onTap: () => _openRunDetails(context, session.id),
                      onDelete: () => _confirmDelete(context, repository, session),
                    );
                  }),
                ],
              );
            },
          );
        },
      ),
    );
  }

  List<_DateGroup> _groupByDate(List<RunSessionSummary> sessions) {
    final groups = <String, List<RunSessionSummary>>{};

    for (var session in sessions) {
      final header = RunSummaryHelper.getDateHeader(session.createdAt);
      groups.putIfAbsent(header, () => []).add(session);
    }

    return groups.entries
        .map((e) => _DateGroup(header: e.key, sessions: e.value))
        .toList();
  }

  void _openRunDetails(BuildContext context, String runId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RunDetailsScreen(runId: runId),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    repository,
    RunSessionSummary session,
  ) {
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
                Navigator.pop(context);
                await repository.deleteRun(session.id);
                if (context.mounted) {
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

  void _confirmClearAll(BuildContext context, repository) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear All History'),
          content: const Text(
            'Are you sure you want to clear all history for this calculator? This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);
                await repository.clearRunsForCalculator(calculatorId);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('History cleared')),
                  );
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Clear All'),
            ),
          ],
        );
      },
    );
  }
}

class _DateGroup {
  final String header;
  final List<RunSessionSummary> sessions;

  _DateGroup({required this.header, required this.sessions});
}
