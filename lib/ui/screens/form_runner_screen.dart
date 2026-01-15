import 'package:flutter/material.dart';
import '../../engine/form_engine.dart';
import '../widgets/field_list_item.dart';

/// Main calculation interface screen
/// 
/// Displays the form definition loaded from JSON with beautiful Material 3 design.
/// Shows loading states, error states, and the main calculation interface.
class FormRunnerScreen extends StatefulWidget {
  const FormRunnerScreen({super.key});

  @override
  State<FormRunnerScreen> createState() => _FormRunnerScreenState();
}

class _FormRunnerScreenState extends State<FormRunnerScreen> {
  late final FormEngine _engine;

  @override
  void initState() {
    super.initState();
    _engine = FormEngine();
    _loadForm();
  }

  Future<void> _loadForm() async {
    await _engine.loadForm('assets/forms/average_calc.json');
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: ListenableBuilder(
        listenable: _engine,
        builder: (context, _) {
          if (_engine.isLoading) {
            return _buildLoadingState(context);
          }

          if (_engine.error != null) {
            return _buildErrorState(context);
          }

          if (_engine.formDefinition == null) {
            return _buildEmptyState(context);
          }

          return _buildMainContent(context);
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final theme = Theme.of(context);
    final title = _engine.formDefinition?.title ?? 'Form Runner';

    return AppBar(
      leading: Padding(
        padding: const EdgeInsets.all(12),
        child: Icon(
          Icons.calculate,
          color: theme.colorScheme.primary,
        ),
      ),
      title: Text(title),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'Loading calculator...',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error Loading Form',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _engine.error ?? 'Unknown error occurred',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _loadForm,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Text(
        'No form loaded',
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildMainContent(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final form = _engine.formDefinition!;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Card with title, description, and metadata
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.calculate,
                          size: 32,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            form.title,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (form.description.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        form.description,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildInfoChip(
                          context,
                          icon: Icons.rule,
                          label: 'Validate: ${form.settings.validateOn}',
                        ),
                        _buildInfoChip(
                          context,
                          icon: Icons.precision_manufacturing,
                          label: 'Precision: ${form.settings.decimalPrecision}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Input Fields Section
            Row(
              children: [
                Icon(
                  Icons.input,
                  size: 20,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Input Parameters',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Field list
            ...form.fields.map((field) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FieldListItem(field: field),
              );
            }),

            // Future sections placeholder (for visual feedback)
            if (form.computed.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildFutureSectionPlaceholder(
                context,
                icon: Icons.functions,
                title: 'Computed Fields',
                count: form.computed.length,
                milestone: 'Milestone 4',
              ),
            ],

            if (form.rules.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildFutureSectionPlaceholder(
                context,
                icon: Icons.rule_folder,
                title: 'Validation Rules',
                count: form.rules.length,
                milestone: 'Milestone 6',
              ),
            ],

            if (form.resultMessages.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildFutureSectionPlaceholder(
                context,
                icon: Icons.message,
                title: 'Result Messages',
                count: form.resultMessages.length,
                milestone: 'Milestone 7',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(BuildContext context, {required IconData icon, required String label}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFutureSectionPlaceholder(
    BuildContext context, {
    required IconData icon,
    required String title,
    required int count,
    required String milestone,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      color: colorScheme.surfaceVariant.withOpacity(0.3),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              icon,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$title ($count)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    'Coming in $milestone',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant.withOpacity(0.7),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.lock_outline,
              color: colorScheme.onSurfaceVariant.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}
