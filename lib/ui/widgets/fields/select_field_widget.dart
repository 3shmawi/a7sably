import 'package:flutter/material.dart';
import '../../../engine/form_engine.dart';
import '../../../models/field_definition.dart';
import '../../field_type_ui.dart';

/// Select/Dropdown field widget
class SelectFieldWidget extends StatefulWidget {
  final FieldDefinition field;
  final FormEngine engine;

  const SelectFieldWidget({
    super.key,
    required this.field,
    required this.engine,
  });

  @override
  State<SelectFieldWidget> createState() => _SelectFieldWidgetState();
}

class _SelectFieldWidgetState extends State<SelectFieldWidget> {
  dynamic _selectedValue;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.engine.getValue(widget.field.id);
  }

  void _onChanged(dynamic value) {
    setState(() {
      _selectedValue = value;
    });
    widget.engine.setValue(widget.field.id, value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final options = widget.field.options ?? [];

    if (options.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.warning_amber, color: colorScheme.error),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${widget.field.label}: No options provided',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      );
    }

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

                // Dropdown
                DropdownButtonFormField<dynamic>(
                  initialValue: _selectedValue,
                  decoration: InputDecoration(
                    hintText: widget.field.ui?.hint ?? 'Select an option',
                    prefixIcon: Icon(FieldTypeUI.iconFor(widget.field.type)),
                    errorText: errorText,
                  ),
                  items: options.map((option) {
                    return DropdownMenuItem<dynamic>(
                      value: option.value,
                      child: Text(option.label),
                    );
                  }).toList(),
                  onChanged: _onChanged,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
