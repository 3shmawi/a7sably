import 'package:flutter/material.dart';

/// Utility functions for detecting and handling text direction
class TextDirectionHelper {
  /// Detects if a string starts with an Arabic character
  static bool startsWithArabic(String? text) {
    if (text == null || text.isEmpty) return false;
    
    // Get the first non-whitespace character
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    
    final firstChar = trimmed.codeUnitAt(0);
    
    // Arabic Unicode ranges:
    // 0x0600 - 0x06FF: Arabic
    // 0x0750 - 0x077F: Arabic Supplement
    // 0x08A0 - 0x08FF: Arabic Extended-A
    // 0xFB50 - 0xFDFF: Arabic Presentation Forms-A
    // 0xFE70 - 0xFEFF: Arabic Presentation Forms-B
    return (firstChar >= 0x0600 && firstChar <= 0x06FF) ||
           (firstChar >= 0x0750 && firstChar <= 0x077F) ||
           (firstChar >= 0x08A0 && firstChar <= 0x08FF) ||
           (firstChar >= 0xFB50 && firstChar <= 0xFDFF) ||
           (firstChar >= 0xFE70 && firstChar <= 0xFEFF);
  }

  /// Detects if a string contains any Arabic characters
  static bool containsArabic(String? text) {
    if (text == null || text.isEmpty) return false;
    
    for (int i = 0; i < text.length; i++) {
      final char = text.codeUnitAt(i);
      if ((char >= 0x0600 && char <= 0x06FF) ||
          (char >= 0x0750 && char <= 0x077F) ||
          (char >= 0x08A0 && char <= 0x08FF) ||
          (char >= 0xFB50 && char <= 0xFDFF) ||
          (char >= 0xFE70 && char <= 0xFEFF)) {
        return true;
      }
    }
    return false;
  }

  /// Returns the appropriate TextDirection based on the text content
  static TextDirection getTextDirection(String? text) {
    return startsWithArabic(text) ? TextDirection.rtl : TextDirection.ltr;
  }
}
