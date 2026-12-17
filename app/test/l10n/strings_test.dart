import 'package:flutter_test/flutter_test.dart';
import 'package:jornada/l10n/strings_en.dart';
import 'package:jornada/l10n/strings_es.dart';
import 'package:jornada/l10n/strings_pt.dart';

void main() {
  test('os três idiomas têm as mesmas chaves e nenhum texto vazio', () {
    for (final other in [en, es]) {
      expect(other.keys.toSet(), pt.keys.toSet());
    }
    for (final strings in [pt, en, es]) {
      expect(strings.values.where((value) => value.trim().isEmpty), isEmpty);
    }
  });
}
