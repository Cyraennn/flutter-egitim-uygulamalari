import 'package:flutter/material.dart';

/// Defterdeki bir karenin boyu (piksel). Yazı satırları buna hizalanır.
const double kareBoyu = 24;
const double kenarBoslugu = 2 * kareBoyu; // Kırmızı çizginin soldan uzaklığı

const kagitRengi = Color(0xFFFDFDF8);
const murekkepRengi = Color(0xFF1A3A8F);
const kirmiziKalem = Color(0xFFDC2626); // Çözümde bulunanlar

/// Kareli defter kağıdı arka planı.
class KareliKagit extends StatelessWidget {
  final Widget child;
  const KareliKagit({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _IzgaraBoyayici(), child: child);
  }
}

class _IzgaraBoyayici extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = kagitRengi);

    final cizgi = Paint()
      ..color = const Color(0xFFB9D3EE)
      ..strokeWidth = 0.8;
    for (double x = 0; x <= size.width; x += kareBoyu) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), cizgi);
    }
    for (double y = 0; y <= size.height; y += kareBoyu) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), cizgi);
    }

    // Sol kenardaki kırmızı çizgi
    canvas.drawLine(
      const Offset(kenarBoslugu, 0),
      Offset(kenarBoslugu, size.height),
      Paint()
        ..color = const Color(0xFFE57373)
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
