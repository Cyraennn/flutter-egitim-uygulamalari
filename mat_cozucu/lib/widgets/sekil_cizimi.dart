import 'dart:math';

import 'package:flutter/material.dart';

import '../models/sekil.dart';
import 'adim_karti.dart';
import 'kareli_kagit.dart';

/// Geometri sorusunun şeklini deftere temiz çizer ve çözümü üstüne işler:
/// soruda verilenler mavi mürekkeple, çözümde bulunanlar kırmızı kalemle.
/// Şekle dokununca kırmızılar "?" olur; öğrenci önce kendisi deneyebilir.
class SekilCizimi extends StatefulWidget {
  final Sekil sekil;
  const SekilCizimi(this.sekil, {super.key});

  @override
  State<SekilCizimi> createState() => _SekilCizimiState();
}

class _SekilCizimiState extends State<SekilCizimi> {
  bool _cevaplar = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: () => setState(() => _cevaplar = !_cevaplar),
          child: LayoutBuilder(
            builder: (_, kutu) {
              final g = kutu.maxWidth;
              return CustomPaint(
                size: Size(g, _yukseklik(widget.sekil, g)),
                painter: _SekilRessami(widget.sekil, _cevaplar),
              );
            },
          ),
        ),
        Text(
          _cevaplar
              ? 'Kırmızılar çözümden 👆 Kendin denemek için şekle dokun'
              : 'Cevapları görmek için şekle dokun',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: Colors.black45),
        ),
      ],
    );
  }
}

const double _bosluk = 60; // Yazılar kenarda kesilmesin diye iç pay

/// Şeklin en-boy oranına göre yükseklik; çok basık ya da çok uzun olmasın.
double _yukseklik(Sekil s, double genislik) {
  final c = _Cerceve.of(s);
  final h = (genislik - 2 * _bosluk) * c.yukseklik / c.genislik + 2 * _bosluk;
  return h.clamp(180.0, genislik * 1.2);
}

/// Şeklin matematik koordinatlarındaki sınırları (çemberler dahil).
class _Cerceve {
  final double minX, maxX, minY, maxY;
  const _Cerceve(this.minX, this.maxX, this.minY, this.maxY);

  double get genislik => max(maxX - minX, 1e-6);
  double get yukseklik => max(maxY - minY, 1e-6);

  static _Cerceve of(Sekil s) {
    var minX = double.infinity, maxX = -double.infinity;
    var minY = double.infinity, maxY = -double.infinity;
    void ekle(double x, double y) {
      minX = min(minX, x);
      maxX = max(maxX, x);
      minY = min(minY, y);
      maxY = max(maxY, y);
    }

    for (final n in s.noktalar.values) {
      ekle(n.x, n.y);
    }
    for (final c in s.cemberler) {
      final m = s.noktalar[c.merkez]!;
      ekle(m.x - c.yaricap, m.y - c.yaricap);
      ekle(m.x + c.yaricap, m.y + c.yaricap);
    }
    // Tek doğru üstündeki noktalar gibi düz şekiller sıfır kalınlıkta olmasın
    final pay = max(maxX - minX, maxY - minY) * 0.15;
    if (maxY - minY < pay) {
      minY -= pay;
      maxY += pay;
    }
    if (maxX - minX < pay) {
      minX -= pay;
      maxX += pay;
    }
    return _Cerceve(minX, maxX, minY, maxY);
  }
}

class _SekilRessami extends CustomPainter {
  final Sekil sekil;
  final bool cevaplar;
  _SekilRessami(this.sekil, this.cevaplar);

  late double _olcek;
  late Offset _kaydir;
  late _Cerceve _c;

  /// Bu çizimde yazıların kapladığı yerler; yeni yazı bunlara binmesin.
  final _dolu = <Rect>[];

  /// Matematik koordinatını ekrana çevirir (y ekranda aşağı doğru artar).
  Offset _ekran(String ad) {
    final n = sekil.noktalar[ad]!;
    return _kaydir + Offset((n.x - _c.minX) * _olcek, (_c.maxY - n.y) * _olcek);
  }

  @override
  void paint(Canvas canvas, Size size) {
    _c = _Cerceve.of(sekil);
    _dolu.clear();
    final alanG = size.width - 2 * _bosluk, alanY = size.height - 2 * _bosluk;
    _olcek = min(alanG / _c.genislik, alanY / _c.yukseklik);
    // Şekli ortala
    _kaydir = Offset(
      _bosluk + (alanG - _c.genislik * _olcek) / 2,
      _bosluk + (alanY - _c.yukseklik * _olcek) / 2,
    );

    final noktalar = {for (final ad in sekil.noktalar.keys) ad: _ekran(ad)};
    final agirlik =
        noktalar.values.reduce((a, b) => a + b) / noktalar.length.toDouble();

    // Nokta adlarının yeri önce ayrılır (en önemli yazılar onlar),
    // ama en son çizilir ki çizgilerin üstünde kalsın.
    final adlar = <(TextPainter, Rect)>[];
    for (final e in noktalar.entries) {
      var disari = e.value - agirlik;
      disari = disari.distance < 1
          ? const Offset(0, -1)
          : disari / disari.distance;
      final ressam = _ressam(e.key, false, ad: true);
      adlar.add((ressam, _yerBul(ressam.size, e.value + disari * 16, disari)));
    }

    Paint kalem(Color renk, {double kalinlik = 2.2}) => Paint()
      ..color = renk
      ..strokeWidth = kalinlik
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // 1) Çemberler
    for (final c in sekil.cemberler) {
      final m = noktalar[c.merkez]!;
      final r = c.yaricap * _olcek;
      canvas.drawCircle(m, r, kalem(murekkepRengi));
      if (c.metin.isNotEmpty) {
        // Yarıçapı göster ve yazıyı ortasına koy
        final uc = m + Offset(r * cos(-pi / 5), r * sin(-pi / 5));
        _kesikli(canvas, m, uc, kalem(_renk(c.cevap), kalinlik: 1.4));
        _yaz(
          canvas,
          c.metin,
          (m + uc) / 2 + const Offset(0, -14),
          c.cevap,
          const Offset(0, -1),
        );
      }
    }

    // 2) Kenarlar; yardımcı çizgiler kesikli ve kırmızı
    for (final k in sekil.kenarlar) {
      if (k.yardimci && !cevaplar) continue;
      final a = noktalar[k.a]!, b = noktalar[k.b]!;
      if (k.yardimci) {
        _kesikli(canvas, a, b, kalem(kirmiziKalem, kalinlik: 1.6));
      } else {
        canvas.drawLine(a, b, kalem(murekkepRengi));
      }
    }
    for (final k in sekil.kenarlar) {
      if (k.metin.isEmpty || (k.yardimci && !cevaplar)) continue;
      final a = noktalar[k.a]!, b = noktalar[k.b]!;
      final orta = (a + b) / 2;
      final yon = b - a;
      // Kenara dik yönde, şeklin dışına doğru it
      var dik = Offset(-yon.dy, yon.dx) / max(yon.distance, 1e-6);
      if ((orta - agirlik).dx * dik.dx + (orta - agirlik).dy * dik.dy < 0) {
        dik = -dik;
      }
      _yaz(canvas, k.metin, orta + dik * 18, k.cevap, dik);
    }

    // 3) Açılar
    for (final a in sekil.acilar) {
      final v = noktalar[a.kose]!;
      final y1 = noktalar[a.kol1]! - v, y2 = noktalar[a.kol2]! - v;
      if (y1.distance < 1 || y2.distance < 1) continue;
      final r = (min(y1.distance, y2.distance) * 0.3).clamp(12.0, 26.0);
      final b1 = atan2(y1.dy, y1.dx), b2 = atan2(y2.dy, y2.dx);
      // İki kol arasındaki küçük açıyı (-π..π) seç
      var tarama = b2 - b1;
      while (tarama > pi) {
        tarama -= 2 * pi;
      }
      while (tarama <= -pi) {
        tarama += 2 * pi;
      }
      final firca = kalem(_renk(a.cevap), kalinlik: 1.6);
      if (a.dik) {
        final u1 = y1 / y1.distance * r * 0.7, u2 = y2 / y2.distance * r * 0.7;
        canvas.drawPath(
          Path()
            ..moveTo(v.dx + u1.dx, v.dy + u1.dy)
            ..relativeLineTo(u2.dx, u2.dy)
            ..relativeLineTo(-u1.dx, -u1.dy),
          firca,
        );
      } else {
        canvas.drawArc(
          Rect.fromCircle(center: v, radius: r),
          b1,
          tarama,
          false,
          firca,
        );
      }
      if (a.metin.isNotEmpty) {
        final orta = b1 + tarama / 2;
        // Dar açıda yazı kollara çarpmasın diye biraz daha uzağa koy
        final uzak = r + (tarama.abs() < 0.8 ? 26 : 18);
        final yon = Offset(cos(orta), sin(orta));
        _yaz(canvas, a.metin, v + yon * uzak, a.cevap, yon);
      }
    }

    // 4) Noktalar ve adları
    for (final n in noktalar.values) {
      canvas.drawCircle(n, 3, Paint()..color = murekkepRengi);
    }
    for (final (ressam, yer) in adlar) {
      ressam.paint(canvas, yer.topLeft);
    }
  }

  Color _renk(bool cevap) => cevap ? kirmiziKalem : murekkepRengi;

  TextPainter _ressam(String metin, bool cevap, {bool ad = false}) {
    final gizli = cevap && !cevaplar;
    return TextPainter(
      text: TextSpan(
        text: gizli ? '?' : metin,
        style: elYazisi(
          boyut: ad ? 24 : 21,
          renk: gizli ? murekkepRengi : _renk(cevap),
        ).copyWith(height: 1.1, fontWeight: ad ? FontWeight.w700 : null),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  /// [merkez]e ortalı bir kutu ayırır; başka yazıya çarparsa [itme]
  /// yönünde adım adım uzaklaştırır.
  Rect _yerBul(Size boyut, Offset merkez, Offset itme) {
    var kutu = Rect.fromCenter(
      center: merkez,
      width: boyut.width,
      height: boyut.height,
    );
    final adim = itme.distance < 1e-6
        ? const Offset(0, -6)
        : itme / itme.distance * 6;
    for (var i = 0; i < 10 && _dolu.any((d) => d.overlaps(kutu)); i++) {
      kutu = kutu.shift(adim);
    }
    _dolu.add(kutu);
    return kutu;
  }

  /// Değer yazısı: altındaki çizgiler okunmayı bozmasın diye kağıt renginde
  /// hafif bir zemin koyar. Gizliyken cevaplar "?" olur.
  void _yaz(
    Canvas canvas,
    String metin,
    Offset merkez,
    bool cevap,
    Offset itme,
  ) {
    final ressam = _ressam(metin, cevap);
    final kutu = _yerBul(ressam.size, merkez, itme);
    canvas.drawRRect(
      RRect.fromRectAndRadius(kutu.inflate(2), const Radius.circular(4)),
      Paint()..color = kagitRengi.withValues(alpha: 0.85),
    );
    ressam.paint(canvas, kutu.topLeft);
  }

  void _kesikli(Canvas canvas, Offset a, Offset b, Paint firca) {
    final uzunluk = (b - a).distance;
    if (uzunluk < 1) return;
    final birim = (b - a) / uzunluk;
    for (double t = 0; t < uzunluk; t += 10) {
      canvas.drawLine(a + birim * t, a + birim * min(t + 6, uzunluk), firca);
    }
  }

  @override
  bool shouldRepaint(_SekilRessami eski) =>
      eski.sekil != sekil || eski.cevaplar != cevaplar;
}
