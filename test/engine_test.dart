import 'package:flutter_test/flutter_test.dart';
import '../tool/verify_engine.dart' as engine_checks;

void main() {
  test('Crossword generator, Unicode, input, scoring and boss transitions',
      engine_checks.main);
}
