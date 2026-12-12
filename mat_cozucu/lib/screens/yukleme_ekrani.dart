import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../services/ai_servisi.dart';
import '../services/gecmis_servisi.dart';
import '../tema.dart';
import '../widgets/kareli_kagit.dart';
import 'cozum_ekrani.dart';

/// Yapay zeka çözerken gösterilen animasyonlu ekran.
/// Başarılıysa çözüm ekranına geçer; hata olursa mesajla geri döner.
class YuklemeEkrani extends StatefulWidget {
  final Uint8List foto;
  const YuklemeEkrani({super.key, required this.foto});

  @override
  State<YuklemeEkrani> createState() => _YuklemeEkraniState();
}

class _YuklemeEkraniState extends State<YuklemeEkrani>
    with SingleTickerProviderStateMixin {
  static const _ipuclari = [
    'Soruyu okuyorum… 👀',
    'Hangi dersten olduğuna bakıyorum 📚',
    'Adımları deftere yazıyorum ✏️',
    'İpucu: Test sorularında önce kesin yanlış şıkları ele.',
    'Cevabı kontrol ediyorum 🔍',
    'İpucu: Paragraf sorularında önce soru kökünü oku.',
    'Az kaldı, cevabı kutuya alıyorum 📦',
  ];

  late final AnimationController _kalem = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);
  late final Timer _zamanlayici;
  int _ipucu = 0;

  @override
  void initState() {
    super.initState();
    _zamanlayici = Timer.periodic(const Duration(seconds: 4), (_) {
      setState(() => _ipucu = (_ipucu + 1) % _ipuclari.length);
    });
    _coz();
  }

  Future<void> _coz() async {
    try {
      final cozum = await AiServisi().coz(widget.foto);
      // Geçmişe kaydetme hatası çözümü göstermeyi engellemesin
      await GecmisServisi.ekle(cozum, widget.foto).catchError((_) {});
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              CozumEkrani(cozum: cozum, resim: MemoryImage(widget.foto)),
        ),
      );
    } on CozumHatasi catch (e) {
      if (mounted) Navigator.of(context).pop(e.mesaj);
    } catch (_) {
      if (mounted) {
        Navigator.of(context).pop('Bir şeyler ters gitti, tekrar dene.');
      }
    }
  }

  @override
  void dispose() {
    _kalem.dispose();
    _zamanlayici.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity, // Tüm ekranı kaplasın
        height: double.infinity,
        decoration: const BoxDecoration(gradient: Renk.gradyan),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Kareli kağıt üstünde yazan kalem
                Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: KareliKagit(
                    child: AnimatedBuilder(
                      animation: _kalem,
                      builder: (_, _) {
                        final t = _kalem.value;
                        return Stack(
                          children: [
                            // Kalemin bıraktığı mürekkep çizgisi
                            Positioned(
                              left: 40,
                              top: 118,
                              child: Container(
                                width: 46 + 110 * t, // kalemin ucuna kadar
                                height: 3,
                                decoration: BoxDecoration(
                                  color: murekkepRengi,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 40 + 110 * t,
                              top: 64 + 6 * sin(t * pi * 4),
                              child: Transform.rotate(
                                angle: -0.3 + 0.15 * t,
                                child: const Text(
                                  '✏️',
                                  style: TextStyle(fontSize: 52),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                const Text(
                  'Çözülüyor',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 60,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: Text(
                      _ipuclari[_ipucu],
                      key: ValueKey(_ipucu),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const SizedBox(
                  width: 160,
                  child: LinearProgressIndicator(
                    color: Colors.white,
                    backgroundColor: Colors.white24,
                    minHeight: 6,
                    borderRadius: BorderRadius.all(Radius.circular(3)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
