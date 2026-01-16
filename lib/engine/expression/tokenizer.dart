import 'expression_error.dart';
import 'token.dart';

/// Tokenizes expression strings into tokens
class Tokenizer {
  static const int maxExpressionLength = 200;
  static const int maxTokenCount = 200;

  final String source;
  int _current = 0;
  final List<Token> _tokens = [];

  Tokenizer(this.source) {
    if (source.length > maxExpressionLength) {
      throw ExpressionError(
        'Expression too long (max $maxExpressionLength characters)',
      );
    }
  }

  /// Tokenizes the source string and returns list of tokens
  List<Token> tokenize() {
    _tokens.clear();
    _current = 0;

    while (!_isAtEnd()) {
      _scanToken();
      
      if (_tokens.length > maxTokenCount) {
        throw ExpressionError(
          'Too many tokens (max $maxTokenCount)',
          _current,
        );
      }
    }

    _tokens.add(Token(
      type: TokenType.eof,
      lexeme: '',
      position: _current,
    ));

    return _tokens;
  }

  void _scanToken() {
    final start = _current;
    final char = _advance();

    switch (char) {
      case ' ':
      case '\t':
      case '\n':
      case '\r':
        // Ignore whitespace
        break;

      case '+':
        _addToken(TokenType.plus, '+', start);
        break;

      case '-':
        _addToken(TokenType.minus, '-', start);
        break;

      case '*':
        _addToken(TokenType.multiply, '*', start);
        break;

      case '/':
        _addToken(TokenType.divide, '/', start);
        break;

      case '(':
        _addToken(TokenType.leftParen, '(', start);
        break;

      case ')':
        _addToken(TokenType.rightParen, ')', start);
        break;

      case '>':
        if (_peek() == '=') {
          _advance();
          _addToken(TokenType.greaterEqual, '>=', start);
        } else {
          _addToken(TokenType.greater, '>', start);
        }
        break;

      case '<':
        if (_peek() == '=') {
          _advance();
          _addToken(TokenType.lessEqual, '<=', start);
        } else {
          _addToken(TokenType.less, '<', start);
        }
        break;

      case '=':
        if (_peek() == '=') {
          _advance();
          _addToken(TokenType.equal, '==', start);
        } else {
          throw ExpressionError('Unexpected character: =', start);
        }
        break;

      case '!':
        if (_peek() == '=') {
          _advance();
          _addToken(TokenType.notEqual, '!=', start);
        } else {
          _addToken(TokenType.not, '!', start);
        }
        break;

      case '&':
        if (_peek() == '&') {
          _advance();
          _addToken(TokenType.and, '&&', start);
        } else {
          throw ExpressionError('Unexpected character: &', start);
        }
        break;

      case '|':
        if (_peek() == '|') {
          _advance();
          _addToken(TokenType.or, '||', start);
        } else {
          throw ExpressionError('Unexpected character: |', start);
        }
        break;

      case '?':
        _addToken(TokenType.question, '?', start);
        break;

      case ':':
        _addToken(TokenType.colon, ':', start);
        break;

      default:
        if (_isDigit(char)) {
          _number(start);
        } else if (_isAlpha(char)) {
          _identifier(start);
        } else {
          throw ExpressionError(
            'Unexpected character: $char',
            start,
          );
        }
    }
  }

  void _number(int start) {
    // Note: The first digit has already been consumed by _scanToken's _advance()
    // So we start by consuming remaining digits
    while (!_isAtEnd() && _isDigit(_peek())) {
      _advance();
    }

    // Look for decimal point
    if (!_isAtEnd() && _peek() == '.' && _isDigit(_peekNext())) {
      _advance(); // consume '.'
      while (!_isAtEnd() && _isDigit(_peek())) {
        _advance();
      }
    }

    final lexeme = source.substring(start, _current);
    if (lexeme.isEmpty) {
      throw ExpressionError('Empty number lexeme at position $start', start);
    }
    final value = double.parse(lexeme);
    _addToken(TokenType.number, lexeme, start, value);
  }

  void _identifier(int start) {
    while (!_isAtEnd() && _isAlphaNumeric(_peek())) {
      _advance();
    }

    final lexeme = source.substring(start, _current);
    
    // Check for keywords
    switch (lexeme) {
      case 'true':
        _addToken(TokenType.true_, lexeme, start, true);
        break;
      case 'false':
        _addToken(TokenType.false_, lexeme, start, false);
        break;
      case 'null':
        _addToken(TokenType.null_, lexeme, start, null);
        break;
      default:
        _addToken(TokenType.identifier, lexeme, start);
    }
  }

  void _addToken(TokenType type, String lexeme, int position, [dynamic value]) {
    _tokens.add(Token(
      type: type,
      lexeme: lexeme,
      value: value,
      position: position,
    ));
  }

  String _advance() {
    return source[_current++];
  }

  String _peek() {
    if (_isAtEnd()) return '\0';
    return source[_current];
  }

  String _peekNext() {
    if (_current + 1 >= source.length) return '\0';
    return source[_current + 1];
  }

  bool _isAtEnd() {
    return _current >= source.length;
  }

  bool _isDigit(String char) {
    if (char.isEmpty || char.codeUnitAt(0) == 0) return false;
    final code = char.codeUnitAt(0);
    return code >= '0'.codeUnitAt(0) && code <= '9'.codeUnitAt(0);
  }

  bool _isAlpha(String char) {
    if (char.isEmpty || char.codeUnitAt(0) == 0) return false;
    final code = char.codeUnitAt(0);
    return (code >= 'a'.codeUnitAt(0) && code <= 'z'.codeUnitAt(0)) ||
        (code >= 'A'.codeUnitAt(0) && code <= 'Z'.codeUnitAt(0)) ||
        char == '_';
  }

  bool _isAlphaNumeric(String char) {
    return _isAlpha(char) || _isDigit(char);
  }
}
