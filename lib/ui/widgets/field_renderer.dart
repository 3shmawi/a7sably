import 'package:flutter/material.dart';
import '../../engine/form_engine.dart';
import '../../models/field_definition.dart';
import '../field_type_ui.dart';
import 'fields/number_field_widget.dart';
import 'fields/select_field_widget.dart';
import 'fields/text_field_widget.dart';
import 'fields/unsupported_field_widget.dart';

/// Factory widget that renders the appropriate field widget based on type
class FieldRenderer extends StatelessWidget {
  final FieldDefinition field;
  final FormEngine engine;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final VoidCallback? onFieldSubmitted;

  const FieldRenderer({
    super.key,
    required this.field,
    required this.engine,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    // Check if field type is supported
    if (!FieldTypeUI.isSupported(field.type)) {
      return UnsupportedFieldWidget(field: field);
    }

    // Render appropriate widget based on type
    switch (field.type.toLowerCase()) {
      case 'number':
        return NumberFieldWidget(
          field: field,
          engine: engine,
          focusNode: focusNode,
          textInputAction: textInputAction,
          onFieldSubmitted: onFieldSubmitted,
        );
      
      case 'text':
        return TextFieldWidget(
          field: field,
          engine: engine,
          focusNode: focusNode,
          textInputAction: textInputAction,
          onFieldSubmitted: onFieldSubmitted,
        );
      
      case 'select':
      case 'dropdown':
        return SelectFieldWidget(field: field, engine: engine);
      
      default:
        return UnsupportedFieldWidget(field: field);
    }
  }
}
