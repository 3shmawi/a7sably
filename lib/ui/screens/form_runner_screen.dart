import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../db/database_provider.dart';
import '../../engine/form_engine.dart';
import '../../home/home_screen.dart';
import '../widgets/computed_fields_card.dart';
import '../widgets/debug_values_card.dart';
import '../widgets/field_renderer.dart';
import '../widgets/form_header_card.dart';
import '../widgets/results_card.dart';
import '../widgets/rule_messages_card.dart';
import '../widgets/schema_issues_card.dart';
import '../widgets/validation_summary_banner.dart';

/// Main calculation interface screen with input widgets
class FormRunnerScreen extends StatefulWidget {
  final String calculatorId;

  const FormRunnerScreen({
    super.key,
    required this.calculatorId,
  });

  @override
  State<FormRunnerScreen> createState() => _FormRunnerScreenState();
}

class _FormRunnerScreenState extends State<FormRunnerScreen> {
  late final FormEngine _engine;
  final Map<String, GlobalKey> _fieldKeys = {};
  final Map<String, FocusNode> _focusNodes = {};
  final _repository = DatabaseProvider().repository;
  
  String _calculatorTitle = '';
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _engine = FormEngine();
    _loadForm();
  }

  Future<void> _loadForm() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      // Load calculator from database
      final calculator = await _repository.getById(widget.calculatorId);
      
      if (calculator == null) {
        setState(() {
          _errorMessage = 'Calculator not found';
          _isLoading = false;
        });
        return;
      }

      _calculatorTitle = calculator.title;

      // Load JSON - either from asset or inline
      String jsonContent;
      if (calculator.jsonAssetPath.isNotEmpty) {
        jsonContent = await rootBundle.loadString(calculator.jsonAssetPath);
      } else {
        // For future inline JSON support
        jsonContent = '{}'; // placeholder
      }

      // Parse and load into engine using the new JSON string method
      await _engine.loadFormFromJson(jsonContent);
      
      // Create keys and focus nodes for each field
      if (_engine.formDefinition != null) {
        for (final field in _engine.formDefinition!.fields) {
          _fieldKeys[field.id] = GlobalKey();
          
          // Create focus nodes only for focusable field types
          if (_isFocusableFieldType(field.type)) {
            _focusNodes[field.id] = FocusNode();
          }
        }
      }

      setState(() {
        _isLoading = false;
      });
      
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load calculator: $e';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    // Dispose all focus nodes
    for (final focusNode in _focusNodes.values) {
      focusNode.dispose();
    }
    _engine.dispose();
    super.dispose();
  }

  /// Navigate back to all calculators (smart navigation)
  void _navigateToAllCalculators() {
    if (Navigator.of(context).canPop()) {
      // If we have a navigation stack, pop back to HomeScreen
      Navigator.pop(context);
    } else {
      // If no stack (launched as default), replace with HomeScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
      );
    }
  }

  /// Returns true if the field type is focusable (text/number inputs)
  bool _isFocusableFieldType(String type) {
    return type == 'text' || type == 'number';
  }

  /// Returns the list of focusable field IDs in order
  List<String> _getFocusableFieldIds() {
    if (_engine.formDefinition == null) return [];
    return _engine.formDefinition!.fields
        .where((field) => _isFocusableFieldType(field.type))
        .map((field) => field.id)
        .toList();
  }

  /// Returns true if this is the last focusable field
  bool _isLastFocusable(String fieldId) {
    final focusableIds = _getFocusableFieldIds();
    return focusableIds.isNotEmpty && focusableIds.last == fieldId;
  }

  /// Moves focus to the next focusable field
  void _focusNext(String currentFieldId) {
    final focusableIds = _getFocusableFieldIds();
    final currentIndex = focusableIds.indexOf(currentFieldId);
    
    if (currentIndex >= 0 && currentIndex < focusableIds.length - 1) {
      final nextFieldId = focusableIds[currentIndex + 1];
      final nextFocusNode = _focusNodes[nextFieldId];
      
      if (nextFocusNode != null) {
        nextFocusNode.requestFocus();
        
        // Scroll to the next field
        final nextKey = _fieldKeys[nextFieldId];
        if (nextKey?.currentContext != null) {
          Scrollable.ensureVisible(
            nextKey!.currentContext!,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      }
    } else {
      // Last field - unfocus to close keyboard
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  /// Unfocuses all inputs (closes keyboard)
  void _unfocusAll() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _scrollToFirstError() {
    if (_engine.formDefinition == null) return;

    // Find first field with error
    for (final field in _engine.formDefinition!.fields) {
      final error = _engine.getError(field.id);
      if (error != null) {
        final key = _fieldKeys[field.id];
        if (key?.currentContext != null) {
          Scrollable.ensureVisible(
            key!.currentContext!,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            alignment: 0.2, // Show field near top of screen
          );
          break;
        }
      }
    }
  }

  void _onSubmit() {
    final isValid = _engine.submit();

    if (!isValid) {
      // Scroll to first error
      _scrollToFirstError();
      return;
    }

    // Show success
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Valid ✅'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    // Show values dialog
    _showValuesDialog();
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
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _unfocusAll,
        child: _isLoading
            ? _buildLoadingState(context)
            : _errorMessage != null
                ? _buildCustomErrorState(context)
                : ListenableBuilder(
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
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAllCalculators,
        icon: const Icon(Icons.grid_view),
        label: const Text('All Calculators'),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final title = _calculatorTitle.isNotEmpty 
                  ? _calculatorTitle
                  : (_engine.formDefinition?.title ?? 'Form Runner');

    return AppBar(
     automaticallyImplyLeading: false,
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

  Widget _buildCustomErrorState(BuildContext context) {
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
                  'Error Loading Calculator',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage ?? 'Unknown error occurred',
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

    return Column(
      children: [
        // Validation error banner
        ListenableBuilder(
          listenable: _engine,
          builder: (context, _) {
            return ValidationSummaryBanner(
              errors: _engine.fieldErrors,
              onTap: _scrollToFirstError,
            );
          },
        ),

        // Scrollable content
        Expanded(
          child: SingleChildScrollView(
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

                  // Computed fields section (now active!)
                  if (form.computed.isNotEmpty) ...[
                    ComputedFieldsCard(
                      computed: form.computed,
                      engine: _engine,
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Rule messages section (now active!)
                  if (_engine.globalRules.isNotEmpty || _engine.ruleIssues.isNotEmpty) ...[
                    RuleMessagesCard(
                      rules: _engine.globalRules,
                      issues: _engine.ruleIssues,
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Result messages section (now active!)
                  if (_engine.results.isNotEmpty || _engine.resultIssues.isNotEmpty) ...[
                    ResultsCard(
                      results: _engine.results,
                      issues: _engine.resultIssues,
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Debug values card
                  DebugValuesCard(values: _engine.values),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ],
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
          final focusNode = _focusNodes[field.id];
          final isLastFocusable = _isLastFocusable(field.id);
          final textInputAction = isLastFocusable 
              ? TextInputAction.done 
              : TextInputAction.next;
          
          return Padding(
            key: _fieldKeys[field.id],
            padding: const EdgeInsets.only(bottom: 12),
            child: FieldRenderer(
              field: field,
              engine: _engine,
              focusNode: focusNode,
              textInputAction: textInputAction,
              onFieldSubmitted: () => _focusNext(field.id),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    final form = _engine.formDefinition!;

    return ElevatedButton.icon(
      onPressed: _onSubmit,
      icon: const Icon(Icons.check_circle_outline),
      label: Text(form.settings.submitButtonText),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
    );
  }
}
