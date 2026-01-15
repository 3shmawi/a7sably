import 'package:flutter/material.dart';

/// Banner that displays validation errors summary
class ValidationSummaryBanner extends StatelessWidget {
  final Map<String, String?> errors;
  final VoidCallback? onTap;

  const ValidationSummaryBanner({
    super.key,
    required this.errors,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Filter out null errors
    final errorList = errors.entries
        .where((e) => e.value != null)
        .map((e) => e.value!)
        .toList();

    if (errorList.isEmpty) {
      return const SizedBox.shrink();
    }

    final errorCount = errorList.length;
    final displayErrors = errorList.take(3).toList();

    return Material(
      color: colorScheme.errorContainer,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.error_outline,
                color: colorScheme.onErrorContainer,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      errorCount == 1
                          ? 'Please fix 1 field'
                          : 'Please fix $errorCount fields',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.onErrorContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...displayErrors.map((error) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '• ',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onErrorContainer,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  error,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                    if (errorCount > 3)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'and ${errorCount - 3} more...',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onErrorContainer,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.arrow_downward,
                  color: colorScheme.onErrorContainer,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
