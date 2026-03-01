import 'package:flutter/material.dart';
import '../../models/form_definition.dart';
import '../../utils/text_direction_helper.dart';

/// Header card displaying form metadata
class FormHeaderCard extends StatelessWidget {
  final FormDefinition form;

  const FormHeaderCard({
    super.key,
    required this.form,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title with icon
            Row(
              children: [
                Icon(
                  Icons.calculate,
                  size: 32,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    form.title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                    textDirection: TextDirectionHelper.getTextDirection(form.title),
                  ),
                ),
              ],
            ),

            // Description
            if (form.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                form.description,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textDirection: TextDirectionHelper.getTextDirection(form.description),
              ),
            ],

            // Metadata chips
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildInfoChip(
                  context,
                  icon: Icons.tag,
                  label: 'ID: ${form.formId}',
                ),
                _buildInfoChip(
                  context,
                  icon: Icons.schema,
                  label: 'v${form.schemaVersion}',
                ),
                _buildInfoChip(
                  context,
                  icon: Icons.input,
                  label: '${form.fields.length} fields',
                ),
                if (form.computed.isNotEmpty)
                  _buildInfoChip(
                    context,
                    icon: Icons.functions,
                    label: '${form.computed.length} computed',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(BuildContext context, {required IconData icon, required String label}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
