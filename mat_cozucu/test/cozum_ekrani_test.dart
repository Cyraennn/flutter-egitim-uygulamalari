import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mat_cozucu/models/cozum.dart';
import 'package:mat_cozucu/screens/cozum_ekrani.dart';

/// Canlı denemede modelden gelen gerçek cevaplar (22.10.2026).
final _ornekler = <String, Map<String, dynamic>>{
  'İngilizce (uzun sözel adımlar, şıklı cevap)': {
    'ders': 'İngilizce',
    'soru': 'She _____ in London since 2015.',
    'adimlar': [
      {
        'aciklama': "Cümlede yer alan 'since 2015' (2015'ten beri) ifadesi, eylemin geçmişte başlayıp günümüzde de devam ettiğini gösterir.",
        'ifade': '',
      },
      {
        'aciklama': "Özne tekil üçüncü şahıs olan 'She' olduğu için yardımcı fiil olarak 'has' ve fiilin üçüncü hali olan 'lived' seçilmelidir.",
        'ifade': '',
      },
    ],
    'sonuc': 'B) has lived',
  },
  'Fizik (yazı + formül karışık)': {
    'ders': 'Fizik',
    'soru': r'Sabit $20\text{ m/s}$ hızla giden bir araç $5$ saniyede kaç metre yol alır?',
    'adimlar': [
      {'aciklama': 'Yol = hız × zaman', 'ifade': r'x = v \cdot t'},
    ],
    'sonuc': r'$100\text{ metre}$',
  },
  'Kimya (formül adımı)': {
    'ders': 'Kimya',
    'soru': 'Su molekülünde kaç tane hidrojen atomu vardır?',
    'adimlar': [
      {'aciklama': 'Suyun formülü:', 'ifade': 'H_2O'},
    ],
    'sonuc': 'B) 2',
  },
};

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final e in _ornekler.entries) {
    testWidgets('çözüm ekranı hatasız çiziliyor: ${e.key}', (tester) async {
      // Küçük bir telefon ekranı (360x740)
      tester.view.physicalSize = const Size(1080, 2220);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final c = Cozum.fromJson(e.value);
      await tester.pumpWidget(MaterialApp(home: CozumEkrani(cozum: c)));
      await tester.pump();

      // Testte font indirilemez; bu beklenen hatayı ayıklayıp gerisine bakıyoruz
      Object? hata;
      while ((hata = tester.takeException()) != null) {
        if (!hata.toString().contains('GoogleFonts') &&
            !hata.toString().contains('font')) {
          fail('Beklenmeyen çizim hatası: $hata');
        }
      }
      expect(find.textContaining(c.ders), findsWidgets);
      expect(find.textContaining('Cevap'), findsOneWidget);
    });
  }
}
