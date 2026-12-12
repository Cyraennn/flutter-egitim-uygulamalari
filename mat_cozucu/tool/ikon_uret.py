"""Fotoğraftan profil resmi ve uygulama ikonlarını üretir.

Kullanım: python tool/ikon_uret.py <fotograf_yolu>
Çıktılar (assets/):
  profil.jpg  - 512 px kare, sağ üst köşedeki yuvarlak resim
  ikon.png    - 1024 px, mor halkalı yuvarlak fotoğraf (iOS / eski Android)
  ikon_on.png - 1024 px, şeffaf zeminde ortalı yuvarlak foto (Android adaptive ön katman)
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageOps

MOR = (124, 58, 237)
ASSETS = Path(__file__).resolve().parent.parent / "assets"


def kare_kirp(resim: Image.Image) -> Image.Image:
    """Dikey fotoğrafta yüzler genelde üstte olduğu için üst kısma yakın kırpar."""
    g, y = resim.size
    kenar = min(g, y)
    sol = (g - kenar) // 2
    ust = int((y - kenar) * 0.15) if y > g else (y - kenar) // 2
    return resim.crop((sol, ust, sol + kenar, ust + kenar))


def yuvarlak(resim: Image.Image, cap: int) -> Image.Image:
    resim = resim.resize((cap, cap), Image.LANCZOS).convert("RGBA")
    maske = Image.new("L", (cap, cap), 0)
    ImageDraw.Draw(maske).ellipse((0, 0, cap, cap), fill=255)
    resim.putalpha(maske)
    return resim


def main(yol: str) -> None:
    foto = ImageOps.exif_transpose(Image.open(yol)).convert("RGB")
    kare = kare_kirp(foto)
    ASSETS.mkdir(exist_ok=True)

    kare.resize((512, 512), Image.LANCZOS).save(ASSETS / "profil.jpg", quality=90)

    # iOS / klasik ikon: mor zemin + ortada yuvarlak foto
    ikon = Image.new("RGBA", (1024, 1024), MOR + (255,))
    ikon.alpha_composite(yuvarlak(kare, 860), (82, 82))
    ikon.save(ASSETS / "ikon.png")

    # Android adaptive: güvenli alan ortadaki ~%60, foto oraya sığmalı
    on = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    on.alpha_composite(yuvarlak(kare, 620), (202, 202))
    on.save(ASSETS / "ikon_on.png")
    print("Tamam:", ", ".join(p.name for p in sorted(ASSETS.iterdir())))


if __name__ == "__main__":
    main(sys.argv[1])
