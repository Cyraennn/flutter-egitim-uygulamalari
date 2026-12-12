// Gerçek OpenRouter'a istek atan deneme. Normal `flutter test`te atlanır;
// çalıştırmak için:
// flutter test test/canli --dart-define=OPENROUTER_API_KEY=... --dart-define=SORU_KLASORU=...
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mat_cozucu/services/ai_servisi.dart';

const _klasor = String.fromEnvironment('SORU_KLASORU');
// Verilirse her çözüm <ad>.json olarak buraya da yazılır.
const _cikti = String.fromEnvironment('CIKTI_KLASORU');

void main() {
  final resimler = _klasor.isEmpty
      ? <File>[]
      : (Directory(_klasor).listSync().whereType<File>().toList()
          ..sort((a, b) => a.path.compareTo(b.path)));

  for (final r in resimler) {
    final ad = r.uri.pathSegments.last;
    test('canlı: $ad', () async {
      final sure = Stopwatch()..start();
      final c = await AiServisi().coz(r.readAsBytesSync());
      // ignore: avoid_print
      print(
        '### $ad (${sure.elapsed.inSeconds} sn)\n'
        '${const JsonEncoder.withIndent('  ').convert(c.toJson())}',
      );
      if (_cikti.isNotEmpty) {
        File('$_cikti/$ad.json').writeAsStringSync(jsonEncode(c.toJson()));
      }
      expect(c.adimlar, isNotEmpty);
      expect(c.sonuc, isNotEmpty);
    }, timeout: const Timeout(Duration(minutes: 3)));
  }
}
