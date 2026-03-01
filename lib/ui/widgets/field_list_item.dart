import 'package:flutter/material.dart';
import '../../models/field_definition.dart';
import '../../utils/text_direction_helper.dart';

/// Material 3 Card widget displaying input field metadata
/// 
/// Shows field information in a beautiful, spacious layout following
/// strict Material 3 design principles with proper spacing, icons, and theme colors
class FieldListItem extends StatelessWidget {
  final FieldDefinition field;

  const FieldListItem({
    super.key,
    required this.field,
  });

  /// Gets an icon for the field type
  IconData _getFieldIcon() {
    switch (field.type.toLowerCase()) {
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
      case 'dropdown':
        return Icons.arrow_drop_down_circle_outlined;
      case 'checkbox':
        return Icons.check_box_outlined;
      default:
        return Icons.input;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: InkWell(
        onTap: () {
          // Future: Navigate to edit or show details
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row: Label + type badge + required indicator
              Row(
                children: [
                  Expanded(
                    child: Text(
                      field.label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: field.required ? FontWeight.bold : FontWeight.normal,
                      ),
                      textDirection: TextDirectionHelper.getTextDirection(field.label),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Type badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getFieldIcon(),
                          size: 16,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          field.type,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (field.required) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.star,
                      size: 16,
                      color: colorScheme.error,
                    ),
                  ],
                ],
              ),

              // Hint row (if present)
              if (field.ui?.hint != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        field.ui!.hint!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              // Constraints row (if present)
              if (field.constraints != null && _hasConstraints(field.constraints!)) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: _buildConstraintChips(context, field.constraints!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Checks if constraints object has any non-null values
  bool _hasConstraints(FieldConstraints constraints) {
    return constraints.min != null ||
        constraints.max != null ||
        constraints.step != null ||
        constraints.minLength != null ||
        constraints.maxLength != null ||
        constraints.pattern != null;
  }

  /// Builds constraint chips based on available constraints
  List<Widget> _buildConstraintChips(BuildContext context, FieldConstraints constraints) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final chips = <Widget>[];

    // Range constraint
    if (constraints.min != null && constraints.max != null) {
      chips.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: colorScheme.surfaceVariant.withOpacity(0.5),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'Range: ${constraints.min}–${constraints.max}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ),
      );
    } else if (constraints.min != null) {
      chips.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: colorScheme.surfaceVariant.withOpacity(0.5),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'Min: ${constraints.min}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ),
      );
    } else if (constraints.max != null) {
      chips.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: colorScheme.surfaceVariant.withOpacity(0.5),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'Max: ${constraints.max}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ),
      );
    }

    // Step constraint
    if (constraints.step != null) {
      chips.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: colorScheme.surfaceVariant.withOpacity(0.5),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'Step: ${constraints.step}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ),
      );
    }

    // Length constraints
    if (constraints.minLength != null || constraints.maxLength != null) {
      final lengthText = constraints.minLength != null && constraints.maxLength != null
          ? 'Length: ${constraints.minLength}–${constraints.maxLength}'
          : constraints.minLength != null
              ? 'Min length: ${constraints.minLength}'
              : 'Max length: ${constraints.maxLength}';
      
      chips.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: colorScheme.surfaceVariant.withOpacity(0.5),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            lengthText,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ),
      );
    }

    return chips;
  }
}
