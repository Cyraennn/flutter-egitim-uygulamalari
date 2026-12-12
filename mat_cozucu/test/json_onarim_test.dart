import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mat_cozucu/services/ai_servisi.dart';

String coz(String ham) =>
    (jsonDecode(AiServisi.latexKacisOnar(ham)) as Map)['a'] as String;

void main() {
  group('LaTeX kaçış onarımı', () {
    test('tek ters bölülü \\circ okunabiliyor', () {
      expect(coz(r'{"a": "$40^\circ$"}'), r'$40^\circ$');
    });
    test('\\frac ve \\times sessizce bozulmuyor', () {
      expect(coz(r'{"a": "\frac{1}{2} \times 3"}'), r'\frac{1}{2} \times 3');
    });
    test('doğru yazılmış çift ters bölüye dokunulmuyor', () {
      expect(
        coz(r'{"a": "40^\\circ, \\frac{1}{2}"}'),
        r'40^\circ, \frac{1}{2}',
      );
    });
    test('geçerli kaçışlar korunuyor', () {
      expect(coz(r'{"a": "\"x\" ç a\n b"}'), '"x" ç a\n b');
    });
    test('harfle süren \\n LaTeX sayılıyor (\\neq), yeni satır değil', () {
      expect(coz(r'{"a": "x \neq 3"}'), r'x \neq 3');
    });
    test('\\{ ve \\( gibi geçersiz kaçışlar onarılıyor', () {
      expect(coz(r'{"a": "\{1\} \(x\)"}'), r'\{1\} \(x\)');
    });
  });

  test('fotoğraf konumu matematik koordinatına çevriliyor', () {
    final sekil = {
      'noktalar': [
        {
          'ad': 'A',
          'konum': [100, 500],
        },
        {
          'ad': 'B',
          'konum': [900, 0],
        },
        {'ad': 'Z', 'konum': 'bozuk'},
      ],
    };
    AiServisi.konumlariCevir(sekil, 0.75); // 3:4 dikey fotoğraf
    final n = sekil['noktalar']!;
    expect(n[0]['x'], 375);
    expect(n[0]['y'], -100);
    expect(n[1]['x'], 0);
    expect(n[2].containsKey('x'), isFalse);
  });
}
