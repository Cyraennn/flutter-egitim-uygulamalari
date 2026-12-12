import 'package:flutter_test/flutter_test.dart';
import 'package:mat_cozucu/screens/ana_ekran.dart';
import 'package:mat_cozucu/tema.dart';

void main() {
  test('selamlama saate göre değişir', () {
    String selam(int saat) => selamlama(DateTime(2026, 1, 1, saat)).$1;
    expect(selam(8), startsWith('Günaydın'));
    expect(selam(14), startsWith('İyi günler'));
    expect(selam(20), startsWith('İyi akşamlar'));
    expect(selam(2), startsWith('Geç oldu'));
  });

  test('ders emojisi parça eşleşmesiyle bulunur', () {
    expect(dersEmojisi('Türk Dili ve Edebiyatı'), '📖');
    expect(dersEmojisi('Geometri'), '📐');
    expect(dersEmojisi('İngilizce'), '🌐');
    expect(dersEmojisi('KİMYA'), '🧪');
    expect(dersEmojisi('Bilinmeyen Ders'), '📘');
  });
}
