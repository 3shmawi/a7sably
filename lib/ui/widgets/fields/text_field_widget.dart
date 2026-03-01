import 'package:flutter/material.dart';
import '../../../engine/form_engine.dart';
import '../../../models/field_definition.dart';
import '../../../utils/text_direction_helper.dart';
import '../../field_type_ui.dart';

/// Text input field widget
class TextFieldWidget extends StatefulWidget {
  final FieldDefinition field;
  final FormEngine engine;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final VoidCallback? onFieldSubmitted;

  const TextFieldWidget({
    super.key,
    required this.field,
    required this.engine,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  @override
  State<TextFieldWidget> createState() => _TextFieldWidgetState();
}

class _TextFieldWidgetState extends State<TextFieldWidget> {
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
    widget.engine.setValue(
      widget.field.id,
      value.isEmpty ? null : value,
    );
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
                  textDirection: TextDirectionHelper.getTextDirection(_controller.text),
                  decoration: InputDecoration(
                    hintText: widget.field.ui?.hint,
                    prefixIcon: Icon(FieldTypeUI.iconFor(widget.field.type)),
                    errorText: errorText,
                  ),
                  onChanged: _onChanged,
                  onSubmitted: (_) => widget.onFieldSubmitted?.call(),
                  maxLength: widget.field.constraints?.maxLength,
                ),

                // Length constraints info
                if (widget.field.constraints?.minLength != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Minimum length: ${widget.field.constraints!.minLength}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
