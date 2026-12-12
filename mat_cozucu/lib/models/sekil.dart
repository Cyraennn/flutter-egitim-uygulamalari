/// Geometri sorusunun yapay zekâ tarafından tarif edilen çizimi.
/// Koordinatlar matematikteki gibidir: birim serbest, y yukarı doğru artar.
class SekilNoktasi {
  final String ad;
  final double x;
  final double y;
  const SekilNoktasi(this.ad, this.x, this.y);
}

/// İki nokta arasındaki doğru parçası; üstüne uzunluk yazılabilir.
class SekilKenari {
  final String a, b;
  final String metin; // ör. "6", "|AB| = x"; boş olabilir
  final bool cevap; // çözümde bulunan değer mi (kırmızı yazılır)
  final bool yardimci; // çözüm için çizilen yardımcı çizgi (kesikli, kırmızı)
  const SekilKenari(
    this.a,
    this.b, {
    this.metin = '',
    this.cevap = false,
    this.yardimci = false,
  });
}

/// [kose] noktasında, [kol1] ve [kol2] yönleri arasındaki açı.
class SekilAcisi {
  final String kose, kol1, kol2;
  final String metin;
  final bool cevap;
  final bool dik; // 90° ise yay yerine küçük kare çizilir
  const SekilAcisi(
    this.kose,
    this.kol1,
    this.kol2, {
    this.metin = '',
    this.cevap = false,
    this.dik = false,
  });
}

class SekilCemberi {
  final String merkez;
  final double yaricap;
  final String metin;
  final bool cevap;
  const SekilCemberi(
    this.merkez,
    this.yaricap, {
    this.metin = '',
    this.cevap = false,
  });
}

class Sekil {
  final Map<String, SekilNoktasi> noktalar;
  final List<SekilKenari> kenarlar;
  final List<SekilAcisi> acilar;
  final List<SekilCemberi> cemberler;

  const Sekil({
    required this.noktalar,
    this.kenarlar = const [],
    this.acilar = const [],
    this.cemberler = const [],
  });

  /// Bozuk parçaları (olmayan noktaya bağlanan kenar vb.) atlar.
  /// Çizilecek bir şey kalmazsa null döner; ekran şekilsiz devam eder.
  static Sekil? fromJson(Object? json) {
    if (json is! Map) return null;
    final noktalar = <String, SekilNoktasi>{};
    for (final n in _liste(json['noktalar'])) {
      final ad = _yazi(n['ad']);
      final x = n['x'], y = n['y'];
      if (ad.isEmpty || x is! num || y is! num) continue;
      noktalar[ad] = SekilNoktasi(ad, x.toDouble(), y.toDouble());
    }
    bool var_(Object? ad) => noktalar.containsKey(ad);

    final kenarlar = <SekilKenari>[];
    for (final k in _liste(json['kenarlar'])) {
      final uc = k['uc'];
      if (uc is! List || uc.length != 2) continue;
      if (!var_(uc[0]) || !var_(uc[1]) || uc[0] == uc[1]) continue;
      kenarlar.add(
        SekilKenari(
          uc[0] as String,
          uc[1] as String,
          metin: _yazi(k['metin']),
          cevap: k['cevap'] == true,
          yardimci: k['yardimci'] == true,
        ),
      );
    }

    final acilar = <SekilAcisi>[];
    for (final a in _liste(json['acilar'])) {
      final kollar = a['kollar'];
      final kose = a['kose'];
      if (kollar is! List || kollar.length != 2) continue;
      if (!var_(kose) || !var_(kollar[0]) || !var_(kollar[1])) continue;
      if (kollar.contains(kose)) continue;
      acilar.add(
        SekilAcisi(
          kose as String,
          kollar[0] as String,
          kollar[1] as String,
          metin: _yazi(a['metin']),
          cevap: a['cevap'] == true,
          dik: a['dik'] == true,
        ),
      );
    }

    final cemberler = <SekilCemberi>[];
    for (final c in _liste(json['cemberler'])) {
      final r = c['yaricap'];
      if (!var_(c['merkez']) || r is! num || r <= 0) continue;
      cemberler.add(
        SekilCemberi(
          c['merkez'] as String,
          r.toDouble(),
          metin: _yazi(c['metin']),
          cevap: c['cevap'] == true,
        ),
      );
    }

    if (noktalar.length < 2 || (kenarlar.isEmpty && cemberler.isEmpty)) {
      return null;
    }
    return Sekil(
      noktalar: noktalar,
      kenarlar: kenarlar,
      acilar: acilar,
      cemberler: cemberler,
    );
  }

  Map<String, dynamic> toJson() => {
    'noktalar': [
      for (final n in noktalar.values) {'ad': n.ad, 'x': n.x, 'y': n.y},
    ],
    'kenarlar': [
      for (final k in kenarlar)
        {
          'uc': [k.a, k.b],
          'metin': k.metin,
          'cevap': k.cevap,
          'yardimci': k.yardimci,
        },
    ],
    'acilar': [
      for (final a in acilar)
        {
          'kose': a.kose,
          'kollar': [a.kol1, a.kol2],
          'metin': a.metin,
          'cevap': a.cevap,
          'dik': a.dik,
        },
    ],
    'cemberler': [
      for (final c in cemberler)
        {
          'merkez': c.merkez,
          'yaricap': c.yaricap,
          'metin': c.metin,
          'cevap': c.cevap,
        },
    ],
  };

  static Iterable<Map> _liste(Object? v) =>
      v is List ? v.whereType<Map>() : const [];
  static String _yazi(Object? v) => (v ?? '').toString().trim();
}
