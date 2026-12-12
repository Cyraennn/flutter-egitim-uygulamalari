import 'dart:io';

import 'package:flutter/material.dart';

import '../services/gecmis_servisi.dart';
import '../tema.dart';
import '../widgets/adim_karti.dart';
import 'cozum_ekrani.dart';

class GecmisEkrani extends StatefulWidget {
  const GecmisEkrani({super.key});

  @override
  State<GecmisEkrani> createState() => _GecmisEkraniState();
}

class _GecmisEkraniState extends State<GecmisEkrani> {
  List<GecmisKaydi>? _kayitlar;

  @override
  void initState() {
    super.initState();
    _yukle();
  }

  Future<void> _yukle() async {
    final liste = await GecmisServisi.listele();
    if (mounted) setState(() => _kayitlar = liste);
  }

  String _tarih(DateTime t) {
    const aylar = [
      'Oca',
      'Şub',
      'Mar',
      'Nis',
      'May',
      'Haz',
      'Tem',
      'Ağu',
      'Eyl',
      'Eki',
      'Kas',
      'Ara',
    ];
    final dk = t.minute.toString().padLeft(2, '0');
    return '${t.day} ${aylar[t.month - 1]} · ${t.hour}:$dk';
  }

  @override
  Widget build(BuildContext context) {
    final kayitlar = _kayitlar;
    return Scaffold(
      appBar: gradyanAppBar('Geçmiş'),
      body: kayitlar == null
          ? const Center(child: CircularProgressIndicator())
          : kayitlar.isEmpty
          ? _bosDurum()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: kayitlar.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _kart(kayitlar[i]),
            ),
    );
  }

  Widget _bosDurum() => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('📓', style: TextStyle(fontSize: 72)),
          SizedBox(height: 16),
          Text(
            'Defterin henüz boş',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 8),
          Text(
            'Çözdüğün sorular burada birikecek.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    ),
  );

  Widget _kart(GecmisKaydi k) {
    return Dismissible(
      key: ValueKey(k.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      onDismissed: (_) async {
        setState(() => _kayitlar!.remove(k));
        await GecmisServisi.sil(k.id);
      },
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        elevation: 0,
        shadowColor: Renk.mor.withValues(alpha: 0.2),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CozumEkrani(
                cozum: k.cozum,
                resim: FileImage(File(k.resimYolu)),
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(
                    File(k.resimYolu),
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 72,
                      height: 72,
                      color: Renk.lila,
                      child: const Icon(Icons.image_outlined, color: Renk.mor),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 52,
                        child: ClipRect(child: KarisikMetin(k.cozum.soru)),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            _tarih(k.tarih),
                            style: const TextStyle(
                              color: Colors.black45,
                              fontSize: 12,
                            ),
                          ),
                          const Spacer(),
                          _dersRozeti(k.cozum.ders),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dersRozeti(String ders) => Container(
    constraints: const BoxConstraints(maxWidth: 160),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: Renk.lila,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      '${dersEmojisi(ders)} $ders',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: Renk.koyuMor,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
