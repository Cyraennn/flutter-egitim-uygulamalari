import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mat_cozucu/models/cozum.dart';
import 'package:mat_cozucu/models/sekil.dart';
import 'package:mat_cozucu/screens/cozum_ekrani.dart';
import 'package:mat_cozucu/widgets/kareli_kagit.dart';
import 'package:mat_cozucu/widgets/sekil_cizimi.dart';

/// İkizkenar üçgen: taban açıları 70°, tepe açısı x = 40°, yükseklik AH.
final ucgen = {
  'noktalar': [
    {'ad': 'A', 'x': 0, 'y': 5.5},
    {'ad': 'B', 'x': -2, 'y': 0},
    {'ad': 'C', 'x': 2, 'y': 0},
    {'ad': 'H', 'x': 0, 'y': 0},
  ],
  'kenarlar': [
    {
      'uc': ['A', 'B'],
      'metin': '6',
    },
    {
      'uc': ['A', 'C'],
      'metin': '6',
    },
    {
      'uc': ['B', 'C'],
      'metin': '|BC| = 4,1',
      'cevap': true,
    },
    {
      'uc': ['A', 'H'],
      'metin': '',
      'yardimci': true,
    },
    {
      'uc': ['A', 'Z'],
      'metin': 'olmayan nokta',
    }, // atlanmalı
  ],
  'acilar': [
    {
      'kose': 'B',
      'kollar': ['A', 'C'],
      'metin': '70°',
    },
    {
      'kose': 'C',
      'kollar': ['A', 'B'],
      'metin': '70°',
    },
    {
      'kose': 'A',
      'kollar': ['B', 'C'],
      'metin': 'x = 40°',
      'cevap': true,
    },
    {
      'kose': 'H',
      'kollar': ['A', 'C'],
      'metin': '',
      'dik': true,
    },
  ],
  'cemberler': [],
};

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('şekil okunuyor, bozuk parçalar atlanıyor', () {
    final s = Sekil.fromJson(ucgen)!;
    expect(s.noktalar, hasLength(4));
    expect(s.kenarlar, hasLength(4));
    expect(s.kenarlar.where((k) => k.yardimci), hasLength(1));
    expect(s.acilar.last.dik, isTrue);
  });

  test('çizilecek bir şey yoksa şekil yok sayılıyor', () {
    expect(Sekil.fromJson(null), isNull);
    expect(
      Sekil.fromJson({
        'noktalar': [
          {'ad': 'A', 'x': 0, 'y': 0},
        ],
      }),
      isNull,
    );
  });

  test('şekil geçmişe kaydedilip geri okunabiliyor', () {
    final c = Cozum.fromJson({
      'ders': 'Geometri',
      'soru': 's',
      'adimlar': [
        {'aciklama': 'a', 'ifade': ''},
      ],
      'sonuc': 'x = 40°',
      'sekil': ucgen,
    });
    final geri = Cozum.fromJson(c.toJson()).sekil!;
    expect(geri.acilar[2].metin, 'x = 40°');
    expect(geri.acilar[2].cevap, isTrue);
  });

  testWidgets('şekil çiziliyor, dokununca cevaplar gizleniyor', (t) async {
    t.view.physicalSize = const Size(1080, 2220);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);

    final c = Cozum.fromJson({
      'ders': 'Geometri',
      'soru': 'ABC ikizkenar üçgeninde x kaçtır?',
      'adimlar': [
        {'aciklama': 'İç açılar toplamı 180°', 'ifade': '70+70+x=180'},
      ],
      'sonuc': 'C) 40°',
      'sekil': ucgen,
    });
    await t.pumpWidget(MaterialApp(home: CozumEkrani(cozum: c)));
    await t.pump();
    while (t.takeException() != null) {} // test ortamında font indirilemez

    expect(find.byType(SekilCizimi), findsOneWidget);
    await expectLater(
      find.byType(SekilCizimi),
      matchesGoldenFile('goldens/ucgen.png'),
    );
    await t.tap(find.byType(SekilCizimi));
    await t.pump();
    while (t.takeException() != null) {}
    expect(find.textContaining('Cevapları görmek'), findsOneWidget);
  });

  testWidgets('tek başına çember de çiziliyor', (t) async {
    final s = Sekil.fromJson({
      'noktalar': [
        {'ad': 'O', 'x': 0, 'y': 0},
        {'ad': 'A', 'x': 3, 'y': 0},
      ],
      'kenarlar': [],
      'cemberler': [
        {'merkez': 'O', 'yaricap': 3, 'metin': 'r = 3'},
      ],
    })!;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(body: KareliKagit(child: SekilCizimi(s))),
      ),
    );
    while (t.takeException() != null) {}
    expect(find.byType(SekilCizimi), findsOneWidget);
  });
}
