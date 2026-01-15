import 'dart:convert';
import 'package:flutter/material.dart';
import '../../engine/form_engine.dart';
import '../widgets/debug_values_card.dart';
import '../widgets/field_renderer.dart';
import '../widgets/form_header_card.dart';
import '../widgets/schema_issues_card.dart';

/// Main calculation interface screen with input widgets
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
    await _engine.loadForm();
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }

  void _showValuesDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Current Values'),
          content: SingleChildScrollView(
            child: SelectableText(
              const JsonEncoder.withIndent('  ').convert(_engine.values),
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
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

          if (_engine.isError) {
            return _buildErrorState(context);
          }

          if (_engine.isReady) {
            return _buildMainContent(context);
          }

          return _buildIdleState(context);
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
      actions: [
        if (_engine.isReady)
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadForm,
            tooltip: 'Reload form',
          ),
      ],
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

  Widget _buildIdleState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'No form loaded',
            style: theme.textTheme.titleLarge?.copyWith(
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
                  _engine.errorMessage ?? 'Unknown error occurred',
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

  Widget _buildMainContent(BuildContext context) {
    final form = _engine.formDefinition!;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header card
            FormHeaderCard(form: form),

            const SizedBox(height: 24),

            // Schema issues (if any)
            if (_engine.hasSchemaErrors) ...[
              SchemaIssuesCard(issues: _engine.schemaIssues),
              const SizedBox(height: 24),
            ],

            // Input fields (only if no schema errors)
            if (_engine.canRenderForm) ...[
              _buildInputFieldsSection(context),
              const SizedBox(height: 24),

              // Submit button
              _buildSubmitButton(context),
              const SizedBox(height: 24),
            ],

            // Debug values card
            DebugValuesCard(values: _engine.values),

            const SizedBox(height: 24),

            // Future sections placeholders
            if (form.computed.isNotEmpty) ...[
              _buildFutureSectionPlaceholder(
                context,
                icon: Icons.functions,
                title: 'Computed Fields',
                count: form.computed.length,
                milestone: 'Milestone 4',
              ),
              const SizedBox(height: 16),
            ],

            if (form.rules.isNotEmpty) ...[
              _buildFutureSectionPlaceholder(
                context,
                icon: Icons.rule_folder,
                title: 'Validation Rules',
                count: form.rules.length,
                milestone: 'Milestone 6',
              ),
              const SizedBox(height: 16),
            ],

            if (form.resultMessages.isNotEmpty) ...[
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

  Widget _buildInputFieldsSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final form = _engine.formDefinition!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Icon(
              Icons.input,
              size: 20,
              color: colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'Input Fields',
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
            child: FieldRenderer(
              field: field,
              engine: _engine,
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    final form = _engine.formDefinition!;

    return ElevatedButton.icon(
      onPressed: _showValuesDialog,
      icon: const Icon(Icons.check_circle_outline),
      label: Text(form.settings.submitButtonText),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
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
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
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
                      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.lock_outline,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}
