import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';

import '../services/gecmis_servisi.dart';
import '../tema.dart';
import 'kareli_kagit.dart';

/// Deftere bantla yapıştırılmış, hafif yamuk duran beyaz kağıt.
class BantliKart extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double aci; // derece
  const BantliKart({
    super.key,
    required this.child,
    this.onTap,
    this.aci = -1.5,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: aci * pi / 180,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Material(
              color: Colors.white,
              elevation: 6,
              shadowColor: Renk.mor.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(6),
              clipBehavior: Clip.antiAlias,
              child: InkWell(onTap: onTap, child: child),
            ),
          ),
          const Positioned(top: -10, left: 18, child: _Bant(aci: -12)),
          const Positioned(top: -10, right: 18, child: _Bant(aci: 10)),
        ],
      ),
    );
  }
}

/// Yarı saydam pembe bant şeridi.
class _Bant extends StatelessWidget {
  final double aci;
  const _Bant({required this.aci});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.rotate(
        angle: aci * pi / 180,
        child: Container(
          width: 70,
          height: 22,
          decoration: BoxDecoration(
            color: Renk.pembe.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

/// "Son çözülenler" şeridindeki küçük fiş: resim + ders.
class SonCozumFisi extends StatelessWidget {
  final GecmisKaydi kayit;
  final VoidCallback onTap;
  const SonCozumFisi({super.key, required this.kayit, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ders = kayit.cozum.ders;
    return Material(
      color: kagitRengi,
      elevation: 2,
      shadowColor: Renk.mor.withValues(alpha: 0.25),
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 110,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Image.file(
                  File(kayit.resimYolu),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: Renk.lila,
                    child: const Icon(Icons.image_outlined, color: Renk.mor),
                  ),
                ),
              ),
              // Cevap uzun bir cümle olabileceği için fişte dersi gösteriyoruz
              Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                child: Text(
                  '${dersEmojisi(ders)} $ders',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: murekkepRengi,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
