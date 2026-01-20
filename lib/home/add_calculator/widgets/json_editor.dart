import 'package:flutter/material.dart';
import '../add_calculator_controller.dart';

/// JSON editor widget with paste, clear, and format buttons
class JsonEditor extends StatelessWidget {
  final AddCalculatorController controller;
  final TextEditingController textController;

  const JsonEditor({
    super.key,
    required this.controller,
    required this.textController,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.code,
                  size: 20,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'JSON Definition',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Text field
            TextField(
              controller: textController,
              maxLines: null,
              minLines: 10,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
              ),
              decoration: InputDecoration(
                hintText: 'Paste calculator JSON here...',
                hintStyle: TextStyle(
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                  fontFamily: 'monospace',
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest,
                contentPadding: const EdgeInsets.all(12),
              ),
              onChanged: (value) => controller.setText(value),
            ),

            const SizedBox(height: 12),

            // Buttons row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: controller.pasteFromClipboard,
                    icon: const Icon(Icons.content_paste, size: 18),
                    label: const Text('Paste'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: textController.text.isNotEmpty
                        ? () {
                            controller.formatJson();
                            textController.text = controller.text;
                          }
                        : null,
                    icon: const Icon(Icons.format_align_left, size: 18),
                    label: const Text('Format'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: textController.text.isNotEmpty
                        ? () {
                            textController.clear();
                            controller.clear();
                          }
                        : null,
                    icon: const Icon(Icons.clear, size: 18),
                    label: const Text('Clear'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
