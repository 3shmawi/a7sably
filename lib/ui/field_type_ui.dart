import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Registry for field type UI properties (icons, labels, keyboard types)
class FieldTypeUI {
  FieldTypeUI._();

  /// Supported field types in Milestone 2
  static const Set<String> _supportedTypes = {
    'number',
    'text',
    'select',
    'dropdown', // Alias for select
  };

  /// Check if a field type is supported
  static bool isSupported(String type) {
    return _supportedTypes.contains(type.toLowerCase());
  }

  /// Get icon for field type
  static IconData iconFor(String type) {
    switch (type.toLowerCase()) {
      case 'number':
        return Icons.numbers;
      case 'text':
        return Icons.text_fields;
      case 'email':
        return Icons.email_outlined;
      case 'phone':
        return Icons.phone_outlined;
      case 'date':
        return Icons.calendar_today_outlined;
      case 'select':
      case 'dropdown':
        return Icons.arrow_drop_down_circle_outlined;
      case 'checkbox':
        return Icons.check_box_outlined;
      default:
        return Icons.input;
    }
  }

  /// Get human-readable label for field type
  static String labelFor(String type) {
    switch (type.toLowerCase()) {
      case 'number':
        return 'Number';
      case 'text':
        return 'Text';
      case 'email':
        return 'Email';
      case 'phone':
        return 'Phone';
      case 'date':
        return 'Date';
      case 'select':
      case 'dropdown':
        return 'Select';
      case 'checkbox':
        return 'Checkbox';
      default:
        return type;
    }
  }

  /// Get keyboard type for field type
  static TextInputType keyboardFor(String type) {
    switch (type.toLowerCase()) {
      case 'number':
        return TextInputType.number;
      case 'email':
        return TextInputType.emailAddress;
      case 'phone':
        return TextInputType.phone;
      case 'text':
      default:
        return TextInputType.text;
    }
  }

  /// Get input formatters for field type
  static List<TextInputFormatter>? formattersFor(String type, {bool allowDecimal = true}) {
    switch (type.toLowerCase()) {
      case 'number':
        if (allowDecimal) {
          return [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ];
        } else {
          return [
            FilteringTextInputFormatter.digitsOnly,
          ];
        }
      default:
        return null;
    }
  }
}
