import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/gecmis_servisi.dart';
import '../tema.dart';
import '../widgets/adim_karti.dart';
import '../widgets/defter_parcalari.dart';
import '../widgets/kareli_kagit.dart';
import 'cozum_ekrani.dart';
import 'gecmis_ekrani.dart';
import 'kirpma_ekrani.dart';
import 'yukleme_ekrani.dart';

/// Ana ekranın başlığında gösterilecek iki satır: (selam, alt satır).
///
/// TODO(sen): Saate göre değişen selamlamayı yaz. Düşünmen gerekenler:
///  - Hangi saat aralıkları? (sabah / öğle / akşam / gece)
///  - Gece geç saatte çalışıyorsa ne desin? ("Uyku vakti ama bir soru daha 🌙"?)
///  - Alt satır da saate göre değişsin mi, yoksa sabit mi kalsın?
(String, String) selamlama(DateTime simdi) {
  return ('Merhaba ♡', 'bugün ne çözüyoruz?');
}

class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key});

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  static const _seritAdedi = 6;

  final _secici = ImagePicker();
  Uint8List? _foto;
  List<GecmisKaydi> _sonlar = const [];

  @override
  void initState() {
    super.initState();
    GecmisServisi.degisti.addListener(_sonlariYukle);
    _sonlariYukle();
  }

  @override
  void dispose() {
    GecmisServisi.degisti.removeListener(_sonlariYukle);
    super.dispose();
  }

  Future<void> _sonlariYukle() async {
    final liste = await GecmisServisi.sonKayitlar(_seritAdedi);
    if (mounted) setState(() => _sonlar = liste);
  }

  /// Fotoğrafı al → kırpma ekranı → seçilen parça önizlemeye.
  Future<void> _fotoSec(ImageSource kaynak) async {
    try {
      final dosya = await _secici.pickImage(source: kaynak);
      if (dosya == null || !mounted) return;
      final ham = await dosya.readAsBytes();
      if (!mounted) return;
      final kirpilmis = await Navigator.of(context).push<Uint8List>(
        MaterialPageRoute(builder: (_) => KirpmaEkrani(foto: ham)),
      );
      if (kirpilmis != null) setState(() => _foto = kirpilmis);
    } catch (_) {
      _mesaj('Fotoğraf alınamadı. Kamera iznini kontrol et.');
    }
  }

  Future<void> _coz() async {
    final foto = _foto;
    if (foto == null) return;
    // Yükleme ekranı hata olursa mesajı geri döndürür
    final hata = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => YuklemeEkrani(foto: foto)),
    );
    if (hata != null) {
      _mesaj(hata);
    } else if (mounted) {
      setState(() => _foto = null); // Çözüldü; yeni soruya hazır
    }
  }

  void _mesaj(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  void _ac(Widget ekran) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ekran));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KareliKagit(
        child: Column(
          children: [
            // Defter kapağının üst kenarı
            Container(
              height: MediaQuery.paddingOf(context).top + 8,
              decoration: const BoxDecoration(gradient: Renk.gradyan),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  kenarBoslugu + 12,
                  12,
                  20,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _baslik(),
                    const SizedBox(height: 22),
                    Expanded(
                      child: BantliKart(
                        onTap: _foto == null
                            ? () => _fotoSec(ImageSource.camera)
                            : null,
                        child: _foto == null
                            ? _kameraIcerigi()
                            : _onizlemeIcerigi(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _kucukKart(
                            ikon: Icons.photo_library_rounded,
                            yazi: 'Galeri',
                            renk: const Color(0xFF8B5CF6),
                            onTap: () => _fotoSec(ImageSource.gallery),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _kucukKart(
                            ikon: Icons.history_rounded,
                            yazi: 'Geçmiş',
                            renk: Renk.pembe,
                            onTap: () => _ac(const GecmisEkrani()),
                          ),
                        ),
                      ],
                    ),
                    if (_foto != null) ...[
                      const SizedBox(height: 16),
                      GradyanButon(
                        yazi: 'Çöz Bakalım',
                        ikon: Icons.auto_awesome,
                        onPressed: _coz,
                      ),
                    ] else if (_sonlar.isNotEmpty)
                      _sonCozulenler(),
                    SizedBox(height: MediaQuery.paddingOf(context).bottom + 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _baslik() {
    final (selam, altSatir) = selamlama(DateTime.now());
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                selam,
                style: elYazisi(
                  boyut: 38,
                  renk: Renk.koyuMor,
                ).copyWith(height: 1.1, fontWeight: FontWeight.w700),
              ),
              Text(altSatir, style: elYazisi(boyut: 24).copyWith(height: 1.2)),
            ],
          ),
        ),
        const ProfilResmi(boyut: 60),
      ],
    );
  }

  Widget _kameraIcerigi() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            gradient: Renk.gradyan,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Renk.mor.withValues(alpha: 0.4),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.photo_camera_rounded,
            color: Colors.white,
            size: 52,
          ),
        ),
        const SizedBox(height: 20),
        Text('Fotoğraf Çek', style: elYazisi(boyut: 32).copyWith(height: 1.2)),
        const SizedBox(height: 4),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Sorunun fotoğrafını çek, gerisini bana bırak ✨',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
        ),
      ],
    );
  }

  Widget _onizlemeIcerigi() {
    return Stack(
      children: [
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 18, 10, 10),
            child: InteractiveViewer(
              child: Image.memory(_foto!, fit: BoxFit.contain),
            ),
          ),
        ),
        Positioned(
          top: 14,
          right: 10,
          child: IconButton.filled(
            style: IconButton.styleFrom(backgroundColor: Renk.koyuMor),
            tooltip: 'Başka fotoğraf',
            onPressed: () => setState(() => _foto = null),
            icon: const Icon(Icons.close_rounded),
          ),
        ),
      ],
    );
  }

  Widget _sonCozulenler() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Text(
          'Son çözülenler:',
          style: elYazisi(boyut: 24)
              .copyWith(height: 1.2, decoration: TextDecoration.underline),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 120,
          child: ListView.separated(
            key: const Key('son-cozulenler'),
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: _sonlar.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => SonCozumFisi(
              kayit: _sonlar[i],
              onTap: () => _ac(
                CozumEkrani(
                  cozum: _sonlar[i].cozum,
                  resim: FileImage(File(_sonlar[i].resimYolu)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _kucukKart({
    required IconData ikon,
    required String yazi,
    required Color renk,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: Renk.mor.withValues(alpha: 0.25),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: renk.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(ikon, color: renk),
              ),
              const SizedBox(width: 10),
              Text(
                yazi,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
