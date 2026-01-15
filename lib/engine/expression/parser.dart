import 'expression_error.dart';
import 'token.dart';

/// Abstract syntax tree node
abstract class ASTNode {
  double? evaluate(Map<String, dynamic> context);
}

/// Number literal node
class NumberNode extends ASTNode {
  final double value;

  NumberNode(this.value);

  @override
  double evaluate(Map<String, dynamic> context) => value;
}

/// Variable reference node
class VariableNode extends ASTNode {
  final String name;

  VariableNode(this.name);

  @override
  double? evaluate(Map<String, dynamic> context) {
    if (!context.containsKey(name)) {
      return null; // Variable not found
    }

    final value = context[name];
    if (value == null) {
      return null; // Variable is null
    }

    if (value is num) {
      return value.toDouble();
    }

    throw ExpressionError('Variable "$name" is not a number');
  }
}

/// Binary operation node
class BinaryOpNode extends ASTNode {
  final ASTNode left;
  final TokenType operator;
  final ASTNode right;

  BinaryOpNode(this.left, this.operator, this.right);

  @override
  double? evaluate(Map<String, dynamic> context) {
    final leftVal = left.evaluate(context);
    final rightVal = right.evaluate(context);

    // If either operand is null, result is null
    if (leftVal == null || rightVal == null) {
      return null;
    }

    switch (operator) {
      case TokenType.plus:
        return leftVal + rightVal;
      case TokenType.minus:
        return leftVal - rightVal;
      case TokenType.multiply:
        return leftVal * rightVal;
      case TokenType.divide:
        if (rightVal == 0) {
          throw ExpressionError('Division by zero');
        }
        return leftVal / rightVal;
      default:
        throw ExpressionError('Unknown operator: $operator');
    }
  }
}

/// Unary operation node
class UnaryOpNode extends ASTNode {
  final TokenType operator;
  final ASTNode operand;

  UnaryOpNode(this.operator, this.operand);

  @override
  double? evaluate(Map<String, dynamic> context) {
    final value = operand.evaluate(context);
    if (value == null) return null;

    switch (operator) {
      case TokenType.minus:
        return -value;
      default:
        throw ExpressionError('Unknown unary operator: $operator');
    }
  }
}

/// Recursive descent parser for expressions
class Parser {
  final List<Token> tokens;
  int _current = 0;

  Parser(this.tokens);

  /// Parses tokens into an AST
  ASTNode parse() {
    try {
      final expr = _expression();
      if (!_isAtEnd()) {
        throw ExpressionError(
          'Unexpected token after expression: ${_peek().lexeme}',
          _peek().position,
        );
      }
      return expr;
    } catch (e) {
      if (e is ExpressionError) rethrow;
      throw ExpressionError('Parse error: $e');
    }
  }

  // expression → term ( ("+" | "-") term )*
  ASTNode _expression() {
    ASTNode expr = _term();

    while (_match([TokenType.plus, TokenType.minus])) {
      final operator = _previous().type;
      final right = _term();
      expr = BinaryOpNode(expr, operator, right);
    }

    return expr;
  }

  // term → unary ( ("*" | "/") unary )*
  ASTNode _term() {
    ASTNode expr = _unary();

    while (_match([TokenType.multiply, TokenType.divide])) {
      final operator = _previous().type;
      final right = _unary();
      expr = BinaryOpNode(expr, operator, right);
    }

    return expr;
  }

  // unary → "-" unary | primary
  ASTNode _unary() {
    if (_match([TokenType.minus])) {
      final operator = _previous().type;
      final right = _unary();
      return UnaryOpNode(operator, right);
    }

    return _primary();
  }

  // primary → NUMBER | IDENTIFIER | "(" expression ")"
  ASTNode _primary() {
    if (_match([TokenType.number])) {
      return NumberNode(_previous().value as double);
    }

    if (_match([TokenType.identifier])) {
      return VariableNode(_previous().lexeme);
    }

    if (_match([TokenType.leftParen])) {
      final expr = _expression();
      _consume(TokenType.rightParen, 'Expected ")" after expression');
      return expr;
    }

    throw ExpressionError(
      'Expected expression, got: ${_peek().lexeme}',
      _peek().position,
    );
  }

  bool _match(List<TokenType> types) {
    for (final type in types) {
      if (_check(type)) {
        _advance();
        return true;
      }
    }
    return false;
  }

  bool _check(TokenType type) {
    if (_isAtEnd()) return false;
    return _peek().type == type;
  }

  Token _advance() {
    if (!_isAtEnd()) _current++;
    return _previous();
  }

  bool _isAtEnd() {
    return _peek().type == TokenType.eof;
  }

  Token _peek() {
    return tokens[_current];
  }

  Token _previous() {
    return tokens[_current - 1];
  }

  void _consume(TokenType type, String message) {
    if (_check(type)) {
      _advance();
      return;
    }

    throw ExpressionError(message, _peek().position);
  }
}
