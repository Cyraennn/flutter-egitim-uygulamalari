import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mat_cozucu/models/cozum.dart';
import 'package:mat_cozucu/services/gecmis_servisi.dart';

void main() {
  late Directory klasor;
  final foto = Uint8List.fromList(
    img.encodeJpg(img.Image(width: 4, height: 4)),
  );
  const cozum = Cozum(
    soru: 'x+1=2',
    adimlar: [Adim(aciklama: '1 çıkar', ifade: 'x=1')],
    sonuc: 'x=1',
  );

  setUp(() async {
    klasor = await Directory.systemTemp.createTemp('gecmis_test');
    GecmisServisi.klasorSaglayici = () async => klasor;
  });

  tearDown(() async {
    GecmisServisi.klasorSaglayici = null;
    await klasor.delete(recursive: true);
  });

  test('ekle → listele kaydı geri veriyor, geçici dosya kalmıyor', () async {
    await GecmisServisi.ekle(cozum, foto);
    final liste = await GecmisServisi.listele();
    expect(liste.single.cozum.sonuc, 'x=1');
    expect(File('${klasor.path}/gecmis.json.tmp').existsSync(), isFalse);
  });

  test(
    'ikinci kayıt eskisini ezmiyor (rename mevcut dosyanın üzerine)',
    () async {
      await GecmisServisi.ekle(cozum, foto);
      await Future.delayed(const Duration(milliseconds: 5)); // farklı id
      await GecmisServisi.ekle(cozum, foto);
      expect((await GecmisServisi.listele()).length, 2);
    },
  );

  test('bozuk dosya yedekleniyor ve sonraki kayıt yedeği silmiyor', () async {
    File('${klasor.path}/gecmis.json').writeAsStringSync('[{"id": "1", bozuk');

    expect(await GecmisServisi.listele(), isEmpty);
    await GecmisServisi.ekle(cozum, foto);

    final yedekler = klasor
        .listSync()
        .whereType<File>()
        .where((f) => f.path.contains('gecmis_bozuk_'))
        .toList();
    expect(yedekler, hasLength(1));
    expect(yedekler.single.readAsStringSync(), contains('bozuk'));
    expect((await GecmisServisi.listele()).length, 1);
  });

  test('sil ve ekle değişiklik bildiriyor', () async {
    final once = GecmisServisi.degisti.value;
    await GecmisServisi.ekle(cozum, foto);
    final id = (await GecmisServisi.listele()).single.id;
    await GecmisServisi.sil(id);
    expect(GecmisServisi.degisti.value, once + 2);
    expect(await GecmisServisi.sonKayitlar(6), isEmpty);
  });
}
