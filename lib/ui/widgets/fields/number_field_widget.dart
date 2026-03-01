import 'package:flutter/material.dart';
import '../../../engine/form_engine.dart';
import '../../../models/field_definition.dart';
import '../../../utils/text_direction_helper.dart';
import '../../field_type_ui.dart';

/// Number input field widget with constraints
class NumberFieldWidget extends StatefulWidget {
  final FieldDefinition field;
  final FormEngine engine;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final VoidCallback? onFieldSubmitted;

  const NumberFieldWidget({
    super.key,
    required this.field,
    required this.engine,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  @override
  State<NumberFieldWidget> createState() => _NumberFieldWidgetState();
}

class _NumberFieldWidgetState extends State<NumberFieldWidget> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final currentValue = widget.engine.getValue(widget.field.id);
    _controller = TextEditingController(
      text: currentValue?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    if (value.isEmpty) {
      widget.engine.setValue(widget.field.id, null);
      return;
    }

    // Try to parse as number
    final parsed = num.tryParse(value);
    if (parsed != null) {
      widget.engine.setValue(widget.field.id, parsed);
    }
  }

  bool _allowDecimal() {
    final step = widget.field.constraints?.step;
    if (step != null && step == step.toInt()) {
      return false; // Integer step means no decimals
    }
    return true; // Allow decimals by default
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.engine,
      builder: (context, _) {
        final errorText = widget.engine.getError(widget.field.id);

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Label with required indicator
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.field.label,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: widget.field.required ? FontWeight.bold : FontWeight.normal,
                        ),
                        textDirection: TextDirectionHelper.getTextDirection(widget.field.label),
                      ),
                    ),
                    if (widget.field.required)
                      Icon(
                        Icons.star,
                        size: 16,
                        color: colorScheme.error,
                      ),
                  ],
                ),

                const SizedBox(height: 12),

                // Input field
                TextField(
                  controller: _controller,
                  focusNode: widget.focusNode,
                  keyboardType: FieldTypeUI.keyboardFor(widget.field.type),
                  textInputAction: widget.textInputAction ?? TextInputAction.done,
                  inputFormatters: FieldTypeUI.formattersFor(
                    widget.field.type,
                    allowDecimal: _allowDecimal(),
                  ),
                  decoration: InputDecoration(
                    hintText: widget.field.ui?.hint,
                    prefixIcon: Icon(FieldTypeUI.iconFor(widget.field.type)),
                    errorText: errorText,
                  ),
                  onChanged: _onChanged,
                  onSubmitted: (_) => widget.onFieldSubmitted?.call(),
                ),

                // Constraints info
                if (widget.field.constraints != null) ...[
                  const SizedBox(height: 8),
                  _buildConstraintsInfo(context),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildConstraintsInfo(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final constraints = widget.field.constraints!;
    final parts = <String>[];

    if (constraints.min != null && constraints.max != null) {
      parts.add('Range: ${constraints.min}–${constraints.max}');
    } else if (constraints.min != null) {
      parts.add('Min: ${constraints.min}');
    } else if (constraints.max != null) {
      parts.add('Max: ${constraints.max}');
    }

    if (constraints.step != null) {
      parts.add('Step: ${constraints.step}');
    }

    if (parts.isEmpty) return const SizedBox.shrink();

    return Text(
      parts.join(' • '),
      style: theme.textTheme.bodySmall?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}
