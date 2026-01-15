import 'expression_error.dart';
import 'token.dart';

/// Abstract syntax tree node that evaluates to dynamic (num, bool, or null)
abstract class ASTNode {
  dynamic evaluate(Map<String, dynamic> context);
}

/// Number literal node
class NumberNode extends ASTNode {
  final double value;

  NumberNode(this.value);

  @override
  double evaluate(Map<String, dynamic> context) => value;
}

/// Boolean literal node
class BoolNode extends ASTNode {
  final bool value;

  BoolNode(this.value);

  @override
  bool evaluate(Map<String, dynamic> context) => value;
}

/// Null literal node
class NullNode extends ASTNode {
  @override
  dynamic evaluate(Map<String, dynamic> context) => null;
}

/// Variable reference node
class VariableNode extends ASTNode {
  final String name;

  VariableNode(this.name);

  @override
  dynamic evaluate(Map<String, dynamic> context) {
    if (!context.containsKey(name)) {
      return null; // Variable not found
    }

    return context[name]; // Return as-is (can be num, bool, null)
  }
}

/// Binary operation node
class BinaryOpNode extends ASTNode {
  final ASTNode left;
  final TokenType operator;
  final ASTNode right;

  BinaryOpNode(this.left, this.operator, this.right);

  @override
  dynamic evaluate(Map<String, dynamic> context) {
    final leftVal = left.evaluate(context);
    final rightVal = right.evaluate(context);

    switch (operator) {
      // Arithmetic operators
      case TokenType.plus:
      case TokenType.minus:
      case TokenType.multiply:
      case TokenType.divide:
        return _evaluateArithmetic(operator, leftVal, rightVal);

      // Comparison operators
      case TokenType.greater:
      case TokenType.greaterEqual:
      case TokenType.less:
      case TokenType.lessEqual:
        return _evaluateComparison(operator, leftVal, rightVal);

      case TokenType.equal:
      case TokenType.notEqual:
        return _evaluateEquality(operator, leftVal, rightVal);

      // Boolean operators
      case TokenType.and:
      case TokenType.or:
        return _evaluateBoolean(operator, leftVal, rightVal);

      default:
        throw ExpressionError('Unknown operator: $operator');
    }
  }

  dynamic _evaluateArithmetic(TokenType op, dynamic left, dynamic right) {
    // If either operand is null, result is null
    if (left == null || right == null) {
      return null;
    }

    // Convert to numbers
    final leftNum = _toNumber(left);
    final rightNum = _toNumber(right);

    if (leftNum == null || rightNum == null) {
      throw ExpressionError('Arithmetic requires numeric operands');
    }

    switch (op) {
      case TokenType.plus:
        return leftNum + rightNum;
      case TokenType.minus:
        return leftNum - rightNum;
      case TokenType.multiply:
        return leftNum * rightNum;
      case TokenType.divide:
        if (rightNum == 0) {
          throw ExpressionError('Division by zero');
        }
        return leftNum / rightNum;
      default:
        throw ExpressionError('Unknown arithmetic operator');
    }
  }

  bool _evaluateComparison(TokenType op, dynamic left, dynamic right) {
    // Null comparisons (except == and !=) return false
    if (left == null || right == null) {
      return false;
    }

    final leftNum = _toNumber(left);
    final rightNum = _toNumber(right);

    if (leftNum == null || rightNum == null) {
      return false; // Can't compare non-numbers
    }

    switch (op) {
      case TokenType.greater:
        return leftNum > rightNum;
      case TokenType.greaterEqual:
        return leftNum >= rightNum;
      case TokenType.less:
        return leftNum < rightNum;
      case TokenType.lessEqual:
        return leftNum <= rightNum;
      default:
        return false;
    }
  }

  bool _evaluateEquality(TokenType op, dynamic left, dynamic right) {
    final isEqual = left == right;
    return op == TokenType.equal ? isEqual : !isEqual;
  }

  bool _evaluateBoolean(TokenType op, dynamic left, dynamic right) {
    final leftBool = _toBool(left);
    final rightBool = _toBool(right);

    switch (op) {
      case TokenType.and:
        return leftBool && rightBool;
      case TokenType.or:
        return leftBool || rightBool;
      default:
        throw ExpressionError('Unknown boolean operator');
    }
  }

  double? _toNumber(dynamic value) {
    if (value is num) return value.toDouble();
    return null;
  }

  bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value == null) return false; // Null is falsy
    if (value is num) return value != 0; // 0 is falsy
    return false; // Default to false for safety
  }
}

/// Unary operation node
class UnaryOpNode extends ASTNode {
  final TokenType operator;
  final ASTNode operand;

  UnaryOpNode(this.operator, this.operand);

  @override
  dynamic evaluate(Map<String, dynamic> context) {
    final value = operand.evaluate(context);

    switch (operator) {
      case TokenType.minus:
        if (value == null) return null;
        if (value is num) return -value;
        throw ExpressionError('Unary minus requires numeric operand');

      case TokenType.not:
        return !_toBool(value);

      default:
        throw ExpressionError('Unknown unary operator: $operator');
    }
  }

  bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value == null) return false;
    if (value is num) return value != 0;
    return false;
  }
}

/// Ternary conditional node (condition ? trueExpr : falseExpr)
class TernaryNode extends ASTNode {
  final ASTNode condition;
  final ASTNode trueExpr;
  final ASTNode falseExpr;

  TernaryNode(this.condition, this.trueExpr, this.falseExpr);

  @override
  dynamic evaluate(Map<String, dynamic> context) {
    final condValue = condition.evaluate(context);
    final condBool = _toBool(condValue);

    // Lazy evaluation: only evaluate chosen branch
    if (condBool) {
      return trueExpr.evaluate(context);
    } else {
      return falseExpr.evaluate(context);
    }
  }

  bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value == null) return false;
    if (value is num) return value != 0;
    return false;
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

  // expression → ternary
  ASTNode _expression() {
    return _ternary();
  }

  // ternary → or ( "?" expression ":" ternary )?
  // Right-associative: a ? b : c ? d : e  =>  a ? b : (c ? d : e)
  ASTNode _ternary() {
    ASTNode expr = _or();

    if (_match([TokenType.question])) {
      final trueExpr = _expression(); // Allow nested ternaries in true branch
      _consume(TokenType.colon, 'Expected ":" after true expression in ternary');
      final falseExpr = _ternary(); // Right-associative
      return TernaryNode(expr, trueExpr, falseExpr);
    }

    return expr;
  }

  // or → and ( "||" and )*
  ASTNode _or() {
    ASTNode expr = _and();

    while (_match([TokenType.or])) {
      final operator = _previous().type;
      final right = _and();
      expr = BinaryOpNode(expr, operator, right);
    }

    return expr;
  }

  // and → equality ( "&&" equality )*
  ASTNode _and() {
    ASTNode expr = _equality();

    while (_match([TokenType.and])) {
      final operator = _previous().type;
      final right = _equality();
      expr = BinaryOpNode(expr, operator, right);
    }

    return expr;
  }

  // equality → comparison ( ("==" | "!=") comparison )*
  ASTNode _equality() {
    ASTNode expr = _comparison();

    while (_match([TokenType.equal, TokenType.notEqual])) {
      final operator = _previous().type;
      final right = _comparison();
      expr = BinaryOpNode(expr, operator, right);
    }

    return expr;
  }

  // comparison → term ( (">" | ">=" | "<" | "<=") term )*
  ASTNode _comparison() {
    ASTNode expr = _term();

    while (_match([
      TokenType.greater,
      TokenType.greaterEqual,
      TokenType.less,
      TokenType.lessEqual,
    ])) {
      final operator = _previous().type;
      final right = _term();
      expr = BinaryOpNode(expr, operator, right);
    }

    return expr;
  }

  // term → factor ( ("+" | "-") factor )*
  ASTNode _term() {
    ASTNode expr = _factor();

    while (_match([TokenType.plus, TokenType.minus])) {
      final operator = _previous().type;
      final right = _factor();
      expr = BinaryOpNode(expr, operator, right);
    }

    return expr;
  }

  // factor → unary ( ("*" | "/") unary )*
  ASTNode _factor() {
    ASTNode expr = _unary();

    while (_match([TokenType.multiply, TokenType.divide])) {
      final operator = _previous().type;
      final right = _unary();
      expr = BinaryOpNode(expr, operator, right);
    }

    return expr;
  }

  // unary → ("!" | "-") unary | primary
  ASTNode _unary() {
    if (_match([TokenType.not, TokenType.minus])) {
      final operator = _previous().type;
      final right = _unary();
      return UnaryOpNode(operator, right);
    }

    return _primary();
  }

  // primary → NUMBER | IDENTIFIER | TRUE | FALSE | NULL | "(" expression ")"
  ASTNode _primary() {
    if (_match([TokenType.number])) {
      return NumberNode(_previous().value as double);
    }

    if (_match([TokenType.true_])) {
      return BoolNode(true);
    }

    if (_match([TokenType.false_])) {
      return BoolNode(false);
    }

    if (_match([TokenType.null_])) {
      return NullNode();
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
