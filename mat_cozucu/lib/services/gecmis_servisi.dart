import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../models/cozum.dart';

class GecmisKaydi {
  final String id;
  final DateTime tarih;
  final Cozum cozum;
  final String resimYolu;

  const GecmisKaydi({
    required this.id,
    required this.tarih,
    required this.cozum,
    required this.resimYolu,
  });
}

/// Çözülen soruları telefonda saklar:
/// `belgeler/gecmis/gecmis.json` + her kayıt için `id.jpg` küçük resim.
class GecmisServisi {
  static const _enFazla = 100;

  /// Geçmiş her değiştiğinde artar; ekranlar dinleyip kendini yeniler.
  static final degisti = ValueNotifier<int>(0);

  /// Testlerde gerçek belgeler klasörü yerine geçici klasör vermek için.
  @visibleForTesting
  static Future<Directory> Function()? klasorSaglayici;

  static Future<Directory> _klasor() async {
    final k = klasorSaglayici != null
        ? await klasorSaglayici!()
        : Directory(
            '${(await getApplicationDocumentsDirectory()).path}/gecmis',
          );
    if (!await k.exists()) await k.create(recursive: true);
    return k;
  }

  static Future<File> _jsonDosyasi() async =>
      File('${(await _klasor()).path}/gecmis.json');

  static Future<List<GecmisKaydi>> listele() async {
    final dosya = await _jsonDosyasi();
    if (!await dosya.exists()) return [];
    final klasor = (await _klasor()).path;
    try {
      final liste = jsonDecode(await dosya.readAsString()) as List;
      return liste.map((e) {
        final m = e as Map<String, dynamic>;
        return GecmisKaydi(
          id: m['id'] as String,
          tarih: DateTime.parse(m['tarih'] as String),
          cozum: Cozum.fromJson(m['cozum'] as Map<String, dynamic>),
          resimYolu: '$klasor/${m['id']}.jpg',
        );
      }).toList();
    } catch (_) {
      // Bozuk dosyayı silme: kenara kaldır ki sonraki kayıt üzerine yazmasın
      // ve gerekirse elle kurtarılabilsin.
      final zaman = DateTime.now().millisecondsSinceEpoch;
      try {
        await dosya.rename('$klasor/gecmis_bozuk_$zaman.json');
      } catch (_) {}
      return [];
    }
  }

  /// Ana ekrandaki "Son çözülenler" şeridi için en yeni [adet] kayıt.
  static Future<List<GecmisKaydi>> sonKayitlar(int adet) async =>
      (await listele()).take(adet).toList();

  static Future<void> ekle(Cozum cozum, Uint8List foto) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final klasor = (await _klasor()).path;
    await File('$klasor/$id.jpg')
        .writeAsBytes(await compute(_kucukResim, foto));

    final kayitlar = await listele();
    kayitlar.insert(
      0,
      GecmisKaydi(id: id, tarih: DateTime.now(), cozum: cozum, resimYolu: ''),
    );
    // Sınırı aşanların resimlerini de sil
    for (final eski in kayitlar.skip(_enFazla)) {
      final f = File('$klasor/${eski.id}.jpg');
      if (await f.exists()) await f.delete();
    }
    await _yaz(kayitlar.take(_enFazla).toList());
    degisti.value++;
  }

  static Future<void> sil(String id) async {
    final kayitlar = await listele()
      ..removeWhere((k) => k.id == id);
    await _yaz(kayitlar);
    final f = File('${(await _klasor()).path}/$id.jpg');
    if (await f.exists()) await f.delete();
    degisti.value++;
  }

  /// Önce geçici dosyaya yazar, sonra adını değiştirir. Ad değiştirme tek
  /// adımda olduğu için yazma yarıda kalsa bile eski dosya sağlam kalır.
  static Future<void> _yaz(List<GecmisKaydi> kayitlar) async {
    final dosya = await _jsonDosyasi();
    final gecici = File('${dosya.path}.tmp');
    await gecici.writeAsString(
      jsonEncode(
        kayitlar
            .map(
              (k) => {
                'id': k.id,
                'tarih': k.tarih.toIso8601String(),
                'cozum': k.cozum.toJson(),
              },
            )
            .toList(),
      ),
      flush: true,
    );
    await gecici.rename(dosya.path);
  }

  static Uint8List _kucukResim(Uint8List bytes) {
    final resim = img.decodeImage(bytes);
    if (resim == null) return bytes;
    final kucuk = resim.width > 400 ? img.copyResize(resim, width: 400) : resim;
    return Uint8List.fromList(img.encodeJpg(kucuk, quality: 80));
  }
}
