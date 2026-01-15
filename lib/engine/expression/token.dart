/// Token types for expression parsing
enum TokenType {
  number,
  identifier,
  plus,
  minus,
  multiply,
  divide,
  leftParen,
  rightParen,
  eof,
}

/// Token in an expression
class Token {
  final TokenType type;
  final String lexeme;
  final dynamic value;
  final int position;

  const Token({
    required this.type,
    required this.lexeme,
    this.value,
    required this.position,
  });

  @override
  String toString() {
    if (value != null) {
      return 'Token($type, "$lexeme", $value, pos: $position)';
    }
    return 'Token($type, "$lexeme", pos: $position)';
  }
}
