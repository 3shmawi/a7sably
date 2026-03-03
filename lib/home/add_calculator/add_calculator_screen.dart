import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/schema_gen_config.dart';
import '../../db/database_provider.dart';
import 'generate_calculator_screen.dart';
import '../../ui/screens/form_runner_screen.dart';
import 'add_calculator_controller.dart';
import 'widgets/calculator_preview_card.dart';
import 'widgets/icon_picker.dart';
import 'widgets/json_editor.dart';
import 'widgets/validation_results.dart';

/// Screen for adding a calculator by pasting JSON
class AddCalculatorScreen extends StatefulWidget {
  const AddCalculatorScreen({super.key, this.initialJsonString});

  /// If set, the editor is pre-filled with this JSON and validation is run.
  final String? initialJsonString;

  @override
  State<AddCalculatorScreen> createState() => _AddCalculatorScreenState();
}

class _AddCalculatorScreenState extends State<AddCalculatorScreen> {
  late final AddCalculatorController _controller;
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _controller = AddCalculatorController(DatabaseProvider().repository);
    _textController = TextEditingController();
    final initial = widget.initialJsonString;
    if (initial != null && initial.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _textController.text = initial;
        _controller.setText(initial);
        _controller.validate();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Calculator'),
        actions: [
          if (SchemaGenConfig.isEnabled)
            IconButton(
              icon: const Icon(Icons.auto_awesome),
              tooltip: 'Generate with AI',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GenerateCalculatorScreen(),
                  ),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: 'Help',
            onPressed: () => _showHelp(context),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return Column(
            children: [
              // Main content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header explanation
                      _buildHeaderCard(context, theme, colorScheme)
                          .animate()
                          .fadeIn(duration: 300.ms)
                          .slideY(begin: -0.2, end: 0),

                      const SizedBox(height: 16),

                      // JSON Editor
                      JsonEditor(
                        controller: _controller,
                        textController: _textController,
                      ).animate().fadeIn(delay: 100.ms, duration: 300.ms),

                      const SizedBox(height: 16),

                      // Validate button
                      FilledButton.icon(
                        onPressed: _controller.text.isNotEmpty && !_controller.isValidating
                            ? _controller.validate
                            : null,
                        icon: _controller.isValidating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.check_circle_outline),
                        label: Text(_controller.isValidating ? 'Validating...' : 'Validate'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ).animate().fadeIn(delay: 200.ms, duration: 300.ms),

                      const SizedBox(height: 16),

                      // Validation Results
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: ValidationResults(
                          key: ValueKey('${_controller.report?.isValid}_${_controller.jsonParseError}'),
                          report: _controller.report,
                          jsonParseError: _controller.jsonParseError,
                          lastValidated: _controller.lastValidated,
                        ),
                      ),

                      // Preview (only when valid)
                      if (_controller.isValid && _controller.parsedJson != null) ...[
                        const SizedBox(height: 16),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: CalculatorPreviewCard(
                            key: ValueKey(_controller.parsedJson),
                            json: _controller.parsedJson!,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Settings
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: _buildSettingsSection(context, theme, colorScheme),
                        ),

                        const SizedBox(height: 80), // Space for save button
                      ],
                    ],
                  ),
                ),
              ),

              // Save button (sticky at bottom)
              if (_controller.isValid)
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: SafeArea(
                    top: false,
                    child: FilledButton.icon(
                      onPressed: _controller.canSave ? _handleSave : null,
                      icon: const Icon(Icons.save),
                      label: const Text('Save to Library'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 1, end: 0),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    return Card(
      color: colorScheme.primaryContainer.withValues(alpha: 0.3),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: colorScheme.primary,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Paste a calculator JSON definition. We\'ll validate it before saving.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Icon picker
        IconPicker(
          selectedIcon: _controller.selectedIconName,
          onIconSelected: _controller.setIcon,
        ),

        const SizedBox(height: 12),

        // Set as default toggle
        Card(
          child: SwitchListTile(
            value: _controller.setAsDefault,
            onChanged: _controller.toggleSetAsDefault,
            title: const Text('Set as Default Calculator'),
            subtitle: const Text('Launch this calculator on app start'),
            secondary: Icon(
              Icons.home,
              color: colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleSave() async {
    try {
      final calculator = await _controller.save();
      
      if (calculator == null || !mounted) return;

      // Pop back to home first
      Navigator.pop(context);

      // Show success message on the home screen (using root navigator)
      if (mounted) {
        // Get the navigator from the root context before the widget is disposed
        final navigatorState = Navigator.of(context);
        final scaffoldMessenger = ScaffoldMessenger.of(context);
        
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text('Added "${calculator.title}" to your library'),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () {
                // Navigate using the saved navigator reference
                navigatorState.push(
                  MaterialPageRoute(
                    builder: (_) => FormRunnerScreen(
                      calculatorId: calculator.id,
                    ),
                  ),
                );
              },
            ),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _showHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('JSON Calculator Format'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('A calculator JSON must include:'),
              const SizedBox(height: 8),
              const Text('• schemaVersion: 1'),
              const Text('• formId: unique identifier'),
              const Text('• title: calculator name'),
              const Text('• description: brief description'),
              const Text('• fields: array of input fields'),
              const SizedBox(height: 12),
              const Text('Optional sections:'),
              const SizedBox(height: 8),
              const Text('• computed: calculated fields'),
              const Text('• rules: validation rules'),
              const Text('• resultMessages: output messages'),
              const Text('• settings: display preferences'),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _insertSampleJson();
                },
                icon: const Icon(Icons.code),
                label: const Text('Insert Sample JSON'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _insertSampleJson() {
    const sample = '''{
  "schemaVersion": 1,
  "formId": "my_calculator",
  "title": "My Calculator",
  "description": "A simple calculator",
  "fields": [
    {
      "id": "value_a",
      "label": "Value A",
      "type": "number",
      "required": true
    },
    {
      "id": "value_b",
      "label": "Value B",
      "type": "number",
      "required": true
    }
  ],
  "computed": [
    {
      "id": "sum",
      "label": "Sum",
      "type": "number",
      "dependsOn": ["value_a", "value_b"],
      "expression": "value_a + value_b"
    }
  ]
}''';

    _textController.text = sample;
    _controller.setText(sample);
  }
}
