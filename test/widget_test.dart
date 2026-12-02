import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:orqestra_mobile/state/models.dart';

void main() {
  test('every ARB key exists in both languages (OM-014)', () {
    Set<String> keys(String f) =>
        (jsonDecode(File('lib/l10n/$f').readAsStringSync()) as Map<String, dynamic>).keys.where((k) => !k.startsWith('@')).toSet();
    expect(keys('app_id.arb'), keys('app_en.arb'));
  });

  test('unparseable or malformed records are dropped (OM-012)', () {
    expect(Rec.parse({'kind': 'inbox', 'id': 'a', 'body': '{not json'}), isNull);
    expect(Rec.parse({'kind': 1, 'id': 'a', 'body': '{}'}), isNull);
    final r = Rec.parse({'kind': 'mystery', 'id': 'b', 'updated_ms': 5, 'body': '{"x":1}'});
    expect(r?.i('x'), 1);
  });
}
