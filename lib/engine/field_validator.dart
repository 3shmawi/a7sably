import '../models/field_definition.dart';

/// Validates field values against their definitions and constraints.
class FieldValidator {
  /// Validates a field value and returns an error message if invalid, null if valid.
  ///
  /// Never throws exceptions - returns error messages for any validation issues.
  static String? validate(FieldDefinition field, dynamic value) {
    // 1. Check required
    if (field.required) {
      if (value == null) {
        return '${field.label} is required';
      }
      if (value is String && value.trim().isEmpty) {
        return '${field.label} is required';
      }
    }

    // If value is null and not required, it's valid
    if (value == null) {
      return null;
    }

    // 2. Type-specific validation
    switch (field.type.toLowerCase()) {
      case 'number':
        return _validateNumber(field, value);
      case 'text':
        return _validateText(field, value);
      case 'select':
      case 'dropdown':
        return _validateSelect(field, value);
      default:
        // Unknown types are valid (handled by unsupported widget)
        return null;
    }
  }

  /// Validates number field constraints.
  static String? _validateNumber(FieldDefinition field, dynamic value) {
    // Parse value to number
    num? numValue;
    if (value is num) {
      numValue = value;
    } else if (value is String) {
      numValue = num.tryParse(value);
      if (numValue == null) {
        return '${field.label} must be a valid number';
      }
    } else {
      return '${field.label} must be a number';
    }

    final constraints = field.constraints;
    if (constraints == null) {
      return null;
    }

    // Check min
    if (constraints.min != null && numValue < constraints.min!) {
      if (constraints.max != null) {
        return '${field.label} must be between ${constraints.min} and ${constraints.max}';
      }
      return '${field.label} must be at least ${constraints.min}';
    }

    // Check max
    if (constraints.max != null && numValue > constraints.max!) {
      if (constraints.min != null) {
        return '${field.label} must be between ${constraints.min} and ${constraints.max}';
      }
      return '${field.label} must be at most ${constraints.max}';
    }

    // Check step
    if (constraints.step != null && constraints.step! > 0) {
      final step = constraints.step!;
      final min = constraints.min ?? 0;
      final diff = numValue - min;
      final remainder = diff % step;

      // Allow small floating point tolerance
      const tolerance = 1e-9;
      if (remainder.abs() > tolerance && (step - remainder.abs()) > tolerance) {
        return '${field.label} must be a multiple of $step';
      }
    }

    return null;
  }

  /// Validates text field constraints.
  static String? _validateText(FieldDefinition field, dynamic value) {
    if (value is! String) {
      return '${field.label} must be text';
    }

    final constraints = field.constraints;
    if (constraints == null) {
      return null;
    }

    final length = value.length;

    // Check minLength
    if (constraints.minLength != null && length < constraints.minLength!) {
      return '${field.label} must be at least ${constraints.minLength} characters';
    }

    // Check maxLength
    if (constraints.maxLength != null && length > constraints.maxLength!) {
      return '${field.label} must be at most ${constraints.maxLength} characters';
    }

    // Check pattern (regex)
    if (constraints.pattern != null && constraints.pattern!.isNotEmpty) {
      try {
        final regex = RegExp(constraints.pattern!);
        if (!regex.hasMatch(value)) {
          return '${field.label} format is invalid';
        }
      } catch (e) {
        // Invalid regex in form config
        return 'Invalid validation pattern in form configuration';
      }
    }

    return null;
  }

  /// Validates select/dropdown field constraints.
  static String? _validateSelect(FieldDefinition field, dynamic value) {
    // Required check already done in main validate()
    if (value == null) {
      return null;
    }

    // If options are defined, ensure value is in the list
    if (field.options != null && field.options!.isNotEmpty) {
      final validValues = field.options!.map((opt) => opt.value).toList();
      if (!validValues.contains(value)) {
        return 'Invalid selection for ${field.label}';
      }
    }

    return null;
  }
}
