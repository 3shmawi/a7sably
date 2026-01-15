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
  // Comparison operators
  greater,
  greaterEqual,
  less,
  lessEqual,
  equal,
  notEqual,
  // Boolean operators
  and,
  or,
  not,
  // Literals
  true_,
  false_,
  null_,
  // Ternary operator
  question,
  colon,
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
