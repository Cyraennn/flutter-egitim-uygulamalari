// Geçici önizleme: API çağırmadan örnek bir çözümü kareli kağıtta gösterir.
// Sözel ders görünümünü denemek için [tarihOrnegi]'ni kullan.
import 'package:flutter/material.dart';

import 'models/cozum.dart';
import 'screens/cozum_ekrani.dart';

final matematikOrnegi = Cozum.fromJson({
  'ders': 'Matematik',
  'soru': r'$\frac{2x+3}{5} = 3$ ise x kaçtır?',
  'adimlar': [
    {
      'aciklama': 'İki tarafı 5 ile çarpalım, paydadan kurtulalım.',
      'ifade': r'2x+3 = 15',
    },
    {'aciklama': 'Şimdi iki taraftan 3 çıkaralım.', 'ifade': r'2x = 12'},
    {
      'aciklama': 'Son olarak iki tarafı 2\'ye bölüyoruz.',
      'ifade': r'x = \frac{12}{2} = 6',
    },
  ],
  'sonuc': r'$x = 6$',
});

final tarihOrnegi = Cozum.fromJson({
  'ders': 'Tarih',
  'soru': 'Türkiye Büyük Millet Meclisi hangi yıl açılmıştır?',
  'adimlar': [
    {
      'aciklama': 'Mondros sonrası işgallere karşı Ankara\'da yeni bir meclis toplanmıştır.',
      'ifade': '',
    },
    {'aciklama': 'Meclis 23 Nisan günü açılmıştır.', 'ifade': ''},
  ],
  'sonuc': 'C) 1920',
});

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    home: CozumEkrani(cozum: matematikOrnegi),
  ),
);
