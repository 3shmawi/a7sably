import 'package:flutter/material.dart';

/// Badge widget showing the outcome of a run session
class OutcomeBadge extends StatelessWidget {
  final String outcome;
  final bool compact;

  const OutcomeBadge({
    super.key,
    required this.outcome,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    final config = _getOutcomeConfig(outcome, colorScheme);

    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: config.color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              config.icon,
              size: 14,
              color: config.color,
            ),
            const SizedBox(width: 4),
            Text(
              config.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: config.color,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: config.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: config.color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            config.icon,
            size: 18,
            color: config.color,
          ),
          const SizedBox(width: 6),
          Text(
            config.label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: config.color,
            ),
          ),
        ],
      ),
    );
  }

  _OutcomeConfig _getOutcomeConfig(String outcome, ColorScheme colorScheme) {
    switch (outcome.toLowerCase()) {
      case 'success':
        return _OutcomeConfig(
          label: 'Success',
          icon: Icons.check_circle,
          color: Colors.green,
        );
      case 'blocked':
        return _OutcomeConfig(
          label: 'Blocked',
          icon: Icons.block,
          color: Colors.orange,
        );
      case 'invalid':
        return _OutcomeConfig(
          label: 'Invalid',
          icon: Icons.error,
          color: Colors.red,
        );
      default:
        return _OutcomeConfig(
          label: 'Unknown',
          icon: Icons.help,
          color: colorScheme.outline,
        );
    }
  }
}

class _OutcomeConfig {
  final String label;
  final IconData icon;
  final Color color;

  _OutcomeConfig({
    required this.label,
    required this.icon,
    required this.color,
  });
}
