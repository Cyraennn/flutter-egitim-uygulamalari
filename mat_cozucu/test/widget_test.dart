import 'package:flutter_test/flutter_test.dart';
import 'package:mat_cozucu/models/cozum.dart';

void main() {
  test('Yeni biçim: ders ve karışık sonuç olduğu gibi okunuyor', () {
    final c = Cozum.fromJson({
      'ders': 'Tarih',
      'soru': 'TBMM hangi yıl açıldı?',
      'adimlar': [
        {'aciklama': '23 Nisan 1920', 'ifade': ''},
      ],
      'sonuc': 'C) 1920',
    });
    expect(c.ders, 'Tarih');
    expect(c.sonuc, 'C) 1920');
    expect(c.adimlar.single.ifade, isEmpty);
  });

  test(
    'Eski kayıt (ders yok): Matematik sayılır, sonuç \$...\$ içine alınır',
    () {
      final c = Cozum.fromJson({
        'soru': '2x+3=11',
        'adimlar': [
          {'aciklama': 'İki taraftan 3 çıkar', 'ifade': '2x=8'},
          {'aciklama': 'İki tarafı 2 ye böl', 'ifade': 'x=4'},
        ],
        'sonuc': 'x=4',
      });
      expect(c.ders, 'Matematik');
      expect(c.adimlar.length, 2);
      expect(c.sonuc, r'$x=4$');
    },
  );

  test('toJson → fromJson gidiş-dönüşte veri kaybolmuyor (geçmiş için)', () {
    const ilk = Cozum(
      ders: 'Fizik',
      soru: r"$v = 20\,m/s$ hızla giden araç 5 sn'de kaç metre gider?",
      adimlar: [Adim(aciklama: 'Yol = hız × zaman', ifade: 'x = v t')],
      sonuc: r'$100\,m$',
    );
    final geri = Cozum.fromJson(ilk.toJson());
    expect(geri.ders, 'Fizik');
    expect(geri.soru, ilk.soru);
    expect(geri.adimlar.single.ifade, 'x = v t');
    expect(geri.sonuc, ilk.sonuc);
  });

  test('Adımsız JSON hata verir', () {
    expect(() => Cozum.fromJson({'soru': 'a'}), throwsFormatException);
  });
}
