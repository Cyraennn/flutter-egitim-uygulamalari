import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/cozum.dart';
import '../tema.dart';
import '../widgets/adim_karti.dart';
import '../widgets/kareli_kagit.dart';
import '../widgets/sekil_cizimi.dart';
import '../widgets/soru_ustu_cevap.dart';

class CozumEkrani extends StatefulWidget {
  final Cozum cozum;

  /// Sorunun fotoğrafı; geometride cevaplar bunun üstüne yazılır.
  final ImageProvider? resim;
  const CozumEkrani({super.key, required this.cozum, this.resim});

  @override
  State<CozumEkrani> createState() => _CozumEkraniState();
}

class _CozumEkraniState extends State<CozumEkrani> {
  final _kagitAnahtari = GlobalKey();
  bool _paylasiliyor = false;

  /// Kağıdı PNG olarak çizip paylaşım menüsünü açar.
  Future<void> _paylas() async {
    setState(() => _paylasiliyor = true);
    try {
      final sinir =
          _kagitAnahtari.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      final resim = await sinir.toImage(pixelRatio: 3);
      final veri = await resim.toByteData(format: ui.ImageByteFormat.png);
      final klasor = await getTemporaryDirectory();
      final dosya = File(
        '${klasor.path}/cozum_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await dosya.writeAsBytes(veri!.buffer.asUint8List());
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(dosya.path)],
          text: '${widget.cozum.ders} çözümüm',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Resim kaydedilemedi.')));
      }
    } finally {
      if (mounted) setState(() => _paylasiliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.cozum;
    return Scaffold(
      appBar: gradyanAppBar(
        '${dersEmojisi(c.ders)} ${c.ders}',
        actions: [
          IconButton(
            tooltip: 'Kaydet / Paylaş',
            onPressed: _paylasiliyor ? null : _paylas,
            icon: _paylasiliyor
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.ios_share),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: RepaintBoundary(
          key: _kagitAnahtari,
          child: KareliKagit(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.sizeOf(context).height,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  kenarBoslugu + kareBoyu / 2,
                  kareBoyu,
                  kareBoyu,
                  kareBoyu * 2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Soru:',
                      style: elYazisi(boyut: 26)
                          .copyWith(decoration: TextDecoration.underline),
                    ),
                    if (c.sekil == null &&
                        widget.resim != null &&
                        c.isaretler.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: kareBoyu / 2),
                        child: SoruUstuCevap(
                          resim: widget.resim!,
                          isaretler: c.isaretler,
                        ),
                      ),
                    if (c.soru.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: kareBoyu / 2,
                        ),
                        child: KarisikMetin(c.soru),
                      ),
                    if (c.sekil != null)
                      Padding(
                        padding: const EdgeInsets.only(top: kareBoyu / 2),
                        child: SekilCizimi(c.sekil!),
                      ),
                    const SizedBox(height: kareBoyu),
                    Text(
                      'Çözüm:',
                      style: elYazisi(boyut: 26)
                          .copyWith(decoration: TextDecoration.underline),
                    ),
                    const SizedBox(height: kareBoyu / 2),
                    for (var i = 0; i < c.adimlar.length; i++)
                      AdimKarti(
                        numara: i + 1,
                        aciklama: c.adimlar[i].aciklama,
                        ifade: c.adimlar[i].ifade,
                      ),
                    if (c.sonuc.isNotEmpty) SonucKutusu(c.sonuc),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
