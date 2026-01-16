import 'package:flutter_test/flutter_test.dart';
import 'package:a7sably/engine/expression/tokenizer.dart';

void main() {
  test('tokenize simple number 10', () {
    final tokenizer = Tokenizer('10');
    final tokens = tokenizer.tokenize();
    
    print('Tokens: ${tokens.length}');
    for (var token in tokens) {
      print('  $token');
    }
    
    expect(tokens.length, 2); // number + EOF
    expect(tokens[0].lexeme, '10');
  });

  test('tokenize 10 - 6', () {
    final tokenizer = Tokenizer('10 - 6');
    final tokens = tokenizer.tokenize();
    
    print('Tokens: ${tokens.length}');
    for (var token in tokens) {
      print('  $token');
    }
    
    expect(tokens.length, 4); // number, minus, number, EOF
  });
}
