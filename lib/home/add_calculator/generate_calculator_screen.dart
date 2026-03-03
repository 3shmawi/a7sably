import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../config/schema_gen_config.dart';
import '../../data/schema_generation_service.dart';
import 'add_calculator_screen.dart';

/// Dedicated screen to describe a calculator and generate JSON with AI.
/// Simple, focused UI with hints and example prompt.
class GenerateCalculatorScreen extends StatefulWidget {
  const GenerateCalculatorScreen({super.key});

  @override
  State<GenerateCalculatorScreen> createState() =>
      _GenerateCalculatorScreenState();
}

class _GenerateCalculatorScreenState extends State<GenerateCalculatorScreen> {
  final _promptController = TextEditingController();
  final _service = SchemaGenerationService();
  String _language = 'en';
  bool _loading = false;

  static const _examplePrompt =
      'The calculator will take three numbers, then calculate the average, '
      'and then subtract 5 if the total is bigger than 100.';

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty) {
      _showError('Please describe the calculator you want.');
      return;
    }
    if (prompt.length > SchemaGenConfig.maxPromptLength) {
      _showError(
        'Description must be at most ${SchemaGenConfig.maxPromptLength} characters.',
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final result = await _service.generate(
        prompt: prompt,
        language: _language,
      );
      if (!mounted) return;
      const encoder = JsonEncoder.withIndent('  ');
      final jsonText = encoder.convert(result.schema);
      if(kDebugMode) {
        log(prompt);
        log(jsonText);
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AddCalculatorScreen(initialJsonString: jsonText),
        ),
      );
    } on SchemaGenerationException catch (e) {
      if (mounted) _showError(e.message);
    } catch (e) {
      if (mounted) _showError('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    if(kDebugMode) {
      log(message);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  void _useExample() {
    _promptController.text = _examplePrompt;
    _promptController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _promptController.text.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate with AI'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              // Headline
              Text(
                'Describe your calculator',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Write what inputs it needs, what to calculate, and any rules '
                '(e.g. “subtract 5 if total is over 100”).',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),

              // Example prompt (tappable)
              Text(
                'Example',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Material(
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: _loading ? null : _useExample,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          size: 24,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Tap to use this example',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Three numbers → calculate the average → '
                                'subtract 5 if the total is bigger than 100.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Your description
              Text(
                'Your description',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _promptController,
                maxLines: 5,
                maxLength: SchemaGenConfig.maxPromptLength,
                decoration: InputDecoration(
                  hintText:
                      'e.g. Three numbers, average them, subtract 5 if total > 100',
                  border: const OutlineInputBorder(),
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                ),
                enabled: !_loading,
              ),
              const SizedBox(height: 20),

              // Language
              Text(
                'Language for labels',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              InputDecorator(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _language,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(value: 'ar', child: Text('Arabic')),
                    ],
                    onChanged: _loading
                        ? null
                        : (v) => setState(() => _language = v ?? 'en'),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Generate button
              FilledButton.icon(
                onPressed: _loading ? null : _generate,
                icon: _loading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.onPrimary,
                        ),
                      )
                    : const Icon(Icons.auto_awesome),
                label: Text(_loading ? 'Generating...' : 'Generate calculator'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
