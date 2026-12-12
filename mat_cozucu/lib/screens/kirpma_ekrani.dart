import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';

import '../tema.dart';

/// Fotoğraftan sadece çözülecek soruyu seçtirir; kırpılmış resmi döndürür.
class KirpmaEkrani extends StatefulWidget {
  final Uint8List foto;
  const KirpmaEkrani({super.key, required this.foto});

  @override
  State<KirpmaEkrani> createState() => _KirpmaEkraniState();
}

class _KirpmaEkraniState extends State<KirpmaEkrani> {
  final _kontrol = CropController();
  bool _kirpiliyor = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1B2E),
      appBar: gradyanAppBar('Soruyu Seç'),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Köşelerden sürükleyerek sadece çözülecek soruyu çerçevele ✂️',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 15),
            ),
          ),
          Expanded(
            child: Padding(
              // Köşe tutamaçları ekran kenarına taşmasın
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Crop(
                image: widget.foto,
                controller: _kontrol,
                clipBehavior: Clip.none, // tutamaçlar kesilmesin
                // Çerçeve resmin tamamını kaplayarak başlasın
                initialRectBuilder: InitialRectBuilder.withBuilder(
                  (_, resimAlani) => resimAlani.deflate(4),
                ),
                baseColor: const Color(0xFF1E1B2E),
                maskColor: Colors.black.withValues(alpha: 0.55),
                progressIndicator: const CircularProgressIndicator(
                  color: Renk.lila,
                ),
                cornerDotBuilder: (size, edge) => Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: Renk.pembe,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
                onCropped: (sonuc) {
                  switch (sonuc) {
                    case CropSuccess(:final croppedImage):
                      Navigator.of(context).pop(croppedImage);
                    case CropFailure():
                      setState(() => _kirpiliyor = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Kırpılamadı, tekrar dene.'),
                        ),
                      );
                  }
                },
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white38),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Vazgeç'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: GradyanButon(
                      yazi: _kirpiliyor ? 'Kırpılıyor…' : 'Tamam',
                      ikon: Icons.check_rounded,
                      onPressed: _kirpiliyor
                          ? null
                          : () {
                              setState(() => _kirpiliyor = true);
                              _kontrol.crop();
                            },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
