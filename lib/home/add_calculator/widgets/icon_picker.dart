import 'package:flutter/material.dart';

/// Simple icon picker for selecting calculator icon
class IconPicker extends StatefulWidget {
  final String selectedIcon;
  final ValueChanged<String> onIconSelected;

  const IconPicker({
    super.key,
    required this.selectedIcon,
    required this.onIconSelected,
  });

  // Using emoji icons for colorful, expressive visuals
  static const quickIcons = [
    '🧮', '🧾', '💯', '💳', '💰', '🍽️',
    '⛽', '💪', '💼', '🏠', '🎓', '🛒',
    '🔧', '🔬', '🧠', '❤️', '🎨', '📊',
    '📈', '🎯', '⚡', '🔥', '✨', '🌟',
  ];

  @override
  State<IconPicker> createState() => _IconPickerState();
}

class _IconPickerState extends State<IconPicker> {
  late TextEditingController _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.selectedIcon);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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
            Row(
              children: [
                Text(
                  'Icon',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '(Paste any emoji)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Text field for pasting emoji
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                hintText: 'Paste emoji here',
                hintStyle: const TextStyle(fontSize: 12),
                errorText: _errorMessage,
                
              ), 
              textAlign: TextAlign.center,
              maxLength: 2, // Most emojis are 1-2 characters
              onChanged: _validateAndUpdate,
            ),

            const SizedBox(height: 12),

            // Quick selection buttons
            Text(
              'Quick select:',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: IconPicker.quickIcons.map((emoji) {
                final isSelected = _controller.text == emoji;
                return InkWell(
                  onTap: () => _selectEmoji(emoji),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colorScheme.primaryContainer
                          : colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                      border: isSelected
                          ? Border.all(
                              color: colorScheme.primary,
                              width: 2,
                            )
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// Validate if the input is a valid emoji
  bool _isValidEmoji(String text) {
    if (text.isEmpty) return false;
    
    // Check if the string contains at least one emoji
    // Emojis are typically in these Unicode ranges
    final emojiRegex = RegExp(
      r'[\u{1F300}-\u{1F9FF}]|' // Emoticons, symbols, pictographs
      r'[\u{2600}-\u{26FF}]|'   // Miscellaneous symbols
      r'[\u{2700}-\u{27BF}]|'   // Dingbats
      r'[\u{1F600}-\u{1F64F}]|' // Emoticons
      r'[\u{1F680}-\u{1F6FF}]|' // Transport and map symbols
      r'[\u{1F1E0}-\u{1F1FF}]', // Flags
      unicode: true,
    );

    return emojiRegex.hasMatch(text);
  }

  void _validateAndUpdate(String value) {
    setState(() {
      if (value.isEmpty) {
        _errorMessage = 'Please enter an emoji';
      } else if (!_isValidEmoji(value)) {
        _errorMessage = 'Please enter a valid emoji';
      } else {
        _errorMessage = null;
        widget.onIconSelected(value);
      }
    });
  }

  void _selectEmoji(String emoji) {
    setState(() {
      _controller.text = emoji;
      _errorMessage = null;
    });
    widget.onIconSelected(emoji);
  }
}
