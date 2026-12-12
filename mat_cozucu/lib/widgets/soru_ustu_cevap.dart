import 'package:flutter/material.dart';

import '../models/cozum.dart';
import 'adim_karti.dart';
import 'kareli_kagit.dart';

/// Soru fotoğrafını gösterir ve geometri işaretlerini (x = 40° gibi)
/// fotoğrafın üstüne, modelin söylediği noktaya kırmızı el yazısıyla yazar.
/// Fotoğrafa dokununca işaretler gizlenir / geri gelir.
class SoruUstuCevap extends StatefulWidget {
  final ImageProvider resim;
  final List<Isaret> isaretler;
  const SoruUstuCevap({
    super.key,
    required this.resim,
    required this.isaretler,
  });

  @override
  State<SoruUstuCevap> createState() => _SoruUstuCevapState();
}

class _SoruUstuCevapState extends State<SoruUstuCevap> {
  ImageStream? _akis;
  late final _dinleyici = ImageStreamListener(
    (bilgi, _) {
      if (!mounted) return;
      setState(() => _oran = bilgi.image.width / bilgi.image.height);
    },
    onError: (_, _) {
      if (mounted) setState(() => _hata = true);
    },
  );
  double? _oran; // genişlik / yükseklik
  bool _hata = false;
  bool _goster = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Etiketleri doğru yere koymak için resmin gerçek en-boy oranı lazım
    final yeni = widget.resim.resolve(createLocalImageConfiguration(context));
    if (yeni.key != _akis?.key) {
      _akis?.removeListener(_dinleyici);
      _akis = yeni..addListener(_dinleyici);
    }
  }

  @override
  void dispose() {
    _akis?.removeListener(_dinleyici);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hata) return const SizedBox.shrink(); // Resim yoksa yazılı soru yeter
    final oran = _oran;
    if (oran == null) {
      return const SizedBox(
        height: 160,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: () => setState(() => _goster = !_goster),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AspectRatio(
              aspectRatio: oran,
              child: LayoutBuilder(
                builder: (_, kutu) => Stack(
                  children: [
                    Positioned.fill(
                      child: Image(image: widget.resim, fit: BoxFit.fill),
                    ),
                    if (_goster)
                      for (final i in widget.isaretler)
                        Positioned(
                          left: i.x * kutu.maxWidth,
                          top: i.y * kutu.maxHeight,
                          // Kayma oranı konuma eşit: soldaki etiket sağa,
                          // sağdaki sola açılır; böylece kenarda kesilmez.
                          child: FractionalTranslation(
                            translation: Offset(-i.x, -i.y),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: kutu.maxWidth * 0.6,
                              ),
                              child: _Etiket(i.metin),
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _goster
              ? 'Kırmızılar çözümden 👆 Gizlemek için resme dokun'
              : 'Cevapları görmek için resme dokun',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: Colors.black45),
        ),
      ],
    );
  }
}

class _Etiket extends StatelessWidget {
  final String metin;
  const _Etiket(this.metin);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        // Arkadaki şekil görünsün ama yazı okunabilsin
        color: Colors.white.withValues(alpha: 0.8),
        border: Border.all(color: kirmiziKalem, width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        metin,
        style: elYazisi(boyut: 22, renk: kirmiziKalem).copyWith(height: 1.15),
      ),
    );
  }
}
