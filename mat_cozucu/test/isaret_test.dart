import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image/image.dart' as img;
import 'package:mat_cozucu/models/cozum.dart';
import 'package:mat_cozucu/screens/cozum_ekrani.dart';
import 'package:mat_cozucu/widgets/soru_ustu_cevap.dart';

final _geometri = {
  'ders': 'Geometri',
  'soru': 'ABC üçgeninde x kaç derecedir?',
  'adimlar': [
    {'aciklama': 'İç açılar toplamı 180°', 'ifade': r'70 + 70 + x = 180'},
  ],
  'sonuc': 'C) 40°',
  'isaretler': [
    {
      'metin': 'x = 40°',
      'konum': [250, 500],
    },
    {'metin': 'bozuk', 'konum': 'yok'}, // atlanmalı
    {
      'metin': '',
      'konum': [1, 1],
    }, // atlanmalı
    {
      'metin': 'kenarda',
      'konum': [1200, -50],
    }, // sınıra çekilmeli
  ],
};

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('işaretler [y, x] 0-1000 biçiminden okunuyor, bozuklar atlanıyor', () {
    final c = Cozum.fromJson(_geometri);
    expect(c.isaretler, hasLength(2));
    expect(c.isaretler[0].metin, 'x = 40°');
    expect(c.isaretler[0].x, 0.5);
    expect(c.isaretler[0].y, 0.25);
    expect(c.isaretler[1].x, 0.0);
    expect(c.isaretler[1].y, 1.0);
  });

  test('işaretler geçmişe kaydedilip geri okunabiliyor', () {
    final c = Cozum.fromJson(_geometri);
    final geri = Cozum.fromJson(c.toJson());
    expect(geri.isaretler.first.metin, 'x = 40°');
    expect(geri.isaretler.first.x, 0.5);
  });

  test('eski kayıtlarda işaret yoksa boş liste', () {
    final c = Cozum.fromJson({
      'soru': 's',
      'adimlar': [
        {'aciklama': 'a', 'ifade': ''},
      ],
      'sonuc': '1',
    });
    expect(c.isaretler, isEmpty);
  });

  testWidgets('geometri çözümünde cevap fotoğrafın üstüne yazılıyor', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final foto = Uint8List.fromList(
      img.encodePng(img.Image(width: 400, height: 300)),
    );
    final resim = MemoryImage(foto);
    await tester.pumpWidget(
      MaterialApp(
        home: CozumEkrani(cozum: Cozum.fromJson(_geometri), resim: resim),
      ),
    );
    // Resim çözümü gerçek zamanlı iş; sahte saatin dışında bekliyoruz
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    while (tester.takeException() != null) {} // font indirme hataları

    expect(find.byType(SoruUstuCevap), findsOneWidget);
    expect(find.text('x = 40°'), findsOneWidget);

    // Dokununca gizleniyor
    await tester.tap(find.byType(SoruUstuCevap));
    await tester.pump();
    while (tester.takeException() != null) {}
    expect(find.text('x = 40°'), findsNothing);
  });
}
