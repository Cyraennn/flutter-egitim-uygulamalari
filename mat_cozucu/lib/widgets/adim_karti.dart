import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:google_fonts/google_fonts.dart';

import 'kareli_kagit.dart';

/// El yazısı stili; satır yüksekliği tam bir kareye eşit.
TextStyle elYazisi({double boyut = 22, Color renk = murekkepRengi}) =>
    GoogleFonts.caveat(
      fontSize: boyut,
      color: renk,
      height: kareBoyu / boyut,
      fontWeight: FontWeight.w600,
    );

/// LaTeX ifadeyi mürekkep renginde çizer; bozuk LaTeX gelirse düz metin yazar.
class MatIfade extends StatelessWidget {
  final String tex;
  final double boyut;
  const MatIfade(this.tex, {super.key, this.boyut = 20});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Math.tex(
        tex,
        textStyle: TextStyle(fontSize: boyut, color: murekkepRengi),
        onErrorFallback: (_) => Text(tex, style: elYazisi()),
      ),
    );
  }
}

/// Yazı + formül karışık metin: "$...$" içleri LaTeX, gerisi el yazısı.
/// Satır sonuna gelince alt satıra kayar.
class KarisikMetin extends StatelessWidget {
  final String metin;
  const KarisikMetin(this.metin, {super.key});

  @override
  Widget build(BuildContext context) {
    final parcalar = metin.split(r'$');
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < parcalar.length; i++)
            if (parcalar[i].isEmpty)
              const TextSpan()
            else if (i.isOdd) // tek sıradakiler iki $ arasında kalanlar
              // Satıra sığmayan uzun formül taşmasın, yana kaydırılabilsin
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: MatIfade(parcalar[i]),
              )
            else
              TextSpan(text: parcalar[i], style: elYazisi()),
        ],
      ),
    );
  }
}

/// "1) açıklama" + altında matematik ifadesi.
class AdimKarti extends StatelessWidget {
  final int numara;
  final String aciklama;
  final String ifade;

  const AdimKarti({
    super.key,
    required this.numara,
    required this.aciklama,
    required this.ifade,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: kareBoyu),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$numara) $aciklama', style: elYazisi()),
          if (ifade.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: kareBoyu, top: kareBoyu / 2),
              child: MatIfade(ifade),
            ),
        ],
      ),
    );
  }
}

/// Sonucu kırmızı kalemle çizilmiş bir çerçeve içinde gösterir.
class SonucKutusu extends StatelessWidget {
  final String sonuc;
  const SonucKutusu(this.sonuc, {super.key});

  @override
  Widget build(BuildContext context) {
    const kirmizi = Color(0xFFC62828);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: kareBoyu / 2,
        vertical: kareBoyu / 2,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: kirmizi, width: 2),
        borderRadius: BorderRadius.circular(6),
      ),
      // Cevap artık yazı da olabilir (ör. "B) 1923"), bu yüzden karışık metin
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cevap: ', style: elYazisi(renk: kirmizi, boyut: 24)),
          Flexible(child: KarisikMetin(sonuc)),
        ],
      ),
    );
  }
}
