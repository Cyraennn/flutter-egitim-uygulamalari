import 'sekil.dart';

/// Yapay zekanın döndürdüğü çözümün modelleri.
class Adim {
  final String aciklama; // El yazısıyla yazılacak Türkçe açıklama
  final String ifade; // Formül varsa LaTeX (sözel derslerde genelde boş)

  const Adim({required this.aciklama, required this.ifade});

  factory Adim.fromJson(Map<String, dynamic> json) => Adim(
    aciklama: (json['aciklama'] ?? '').toString(),
    ifade: (json['ifade'] ?? '').toString(),
  );

  Map<String, dynamic> toJson() => {'aciklama': aciklama, 'ifade': ifade};
}

/// Geometri sorularında fotoğrafın üstüne yazılacak etiket (ör. "x = 40°").
/// [x] ve [y] fotoğrafın sol üst köşesinden oransal konumdur (0..1).
class Isaret {
  final String metin;
  final double x;
  final double y;

  const Isaret({required this.metin, required this.x, required this.y});

  /// Model konumu Gemini alışkanlığıyla `[y, x]`, 0-1000 aralığında verir.
  /// Bozuk/eksik konumda null döner; o işaret sessizce atlanır.
  static Isaret? fromJson(Object? json) {
    if (json is! Map) return null;
    final metin = (json['metin'] ?? '').toString().trim();
    final konum = json['konum'];
    if (metin.isEmpty || konum is! List || konum.length < 2) return null;
    final y = konum[0], x = konum[1];
    if (y is! num || x is! num) return null;
    return Isaret(
      metin: metin,
      x: (x / 1000).clamp(0.0, 1.0).toDouble(),
      y: (y / 1000).clamp(0.0, 1.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'metin': metin,
    'konum': [(y * 1000).round(), (x * 1000).round()],
  };
}

class Cozum {
  final String ders; // Yapay zekanın tanıdığı ders: "Fizik", "Tarih"...
  final String soru; // Fotoğraftan okunan soru; formüller $...$ içinde
  final List<Adim> adimlar;
  final String sonuc; // Son cevap; yazı + $...$ içinde formül
  final List<Isaret> isaretler; // Eski kayıtlar: fotoğraf üstü etiketler
  final Sekil? sekil; // Geometride yeniden çizilen şekil

  const Cozum({
    this.ders = 'Matematik',
    required this.soru,
    required this.adimlar,
    required this.sonuc,
    this.isaretler = const [],
    this.sekil,
  });

  factory Cozum.fromJson(Map<String, dynamic> json) {
    final liste = json['adimlar'];
    if (liste is! List || liste.isEmpty) {
      throw const FormatException('Çözüm adımları bulunamadı');
    }
    var sonuc = (json['sonuc'] ?? '').toString().trim();
    final ders = (json['ders'] ?? '').toString().trim();
    // Eski (yalnız matematik) kayıtlarda "ders" yok ve sonuç saf LaTeX'ti;
    // yeni karışık biçimde doğru çizilsin diye $...$ içine alıyoruz.
    if (!json.containsKey('ders') &&
        sonuc.isNotEmpty &&
        !sonuc.contains(r'$')) {
      sonuc = '\$$sonuc\$';
    }
    return Cozum(
      ders: ders.isEmpty ? 'Matematik' : ders,
      soru: (json['soru'] ?? '').toString(),
      adimlar: liste
          .whereType<Map<String, dynamic>>()
          .map(Adim.fromJson)
          .toList(),
      sonuc: sonuc,
      isaretler: [
        if (json['isaretler'] is List)
          for (final i in json['isaretler'] as List) ?Isaret.fromJson(i),
      ],
      sekil: Sekil.fromJson(json['sekil']),
    );
  }

  Map<String, dynamic> toJson() => {
    'ders': ders,
    'soru': soru,
    'adimlar': adimlar.map((a) => a.toJson()).toList(),
    'sonuc': sonuc,
    if (isaretler.isNotEmpty)
      'isaretler': isaretler.map((i) => i.toJson()).toList(),
    if (sekil != null) 'sekil': sekil!.toJson(),
  };
}
