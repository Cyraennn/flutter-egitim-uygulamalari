import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// "Çöz Bakalım" renkleri — mor tonlarını buradan değiştir.
class Renk {
  static const mor = Color(0xFF7C3AED);
  static const koyuMor = Color(0xFF5B21B6);
  static const lila = Color(0xFFEDE9FE);
  static const pembe = Color(0xFFEC4899);
  static const zemin = Color(0xFFF7F5FF);
  static const yazi = Color(0xFF1E1B4B);

  static const gradyan = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [mor, Color(0xFFC026D3)],
  );
}

ThemeData uygulamaTemasi() {
  final temel = ThemeData(
    useMaterial3: true,
    colorSchemeSeed: Renk.mor,
    scaffoldBackgroundColor: Renk.zemin,
    fontFamily: GoogleFonts.nunito().fontFamily,
  );
  return temel.copyWith(
    textTheme: temel.textTheme.apply(
      bodyColor: Renk.yazi,
      displayColor: Renk.yazi,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Renk.koyuMor,
    ),
  );
}

/// Sağ üstteki yuvarlak fotoğraf. Dosya yoksa yer tutucu ikon gösterir.
class ProfilResmi extends StatelessWidget {
  final double boyut;
  const ProfilResmi({super.key, this.boyut = 52});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: boyut,
      height: boyut,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/profil.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            color: Renk.lila,
            child: const Icon(Icons.person, color: Renk.pembe),
          ),
        ),
      ),
    );
  }
}

/// Gradyan dolgulu büyük buton.
class GradyanButon extends StatelessWidget {
  final String yazi;
  final IconData ikon;
  final VoidCallback? onPressed;
  const GradyanButon({
    super.key,
    required this.yazi,
    required this.ikon,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: Renk.gradyan,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Renk.mor.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(ikon, color: Colors.white),
                  const SizedBox(width: 10),
                  Text(
                    yazi,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Geçmiş listesinde, son çözülenler şeridinde ve çözüm başlığında dersin
/// yanında gösterilen emoji. [ders] yapay zekadan gelir ("Fizik", "Tarih"...),
/// yazımı her seferinde birebir aynı olmayabilir; bu yüzden parça eşleşmesi
/// kullanılır ("Türk Dili ve Edebiyatı" da "Edebiyat" da 📖 olur).
/// Tanınmayan dersler için 📘 döner.
String dersEmojisi(String ders) {
  // Türkçe büyük İ/I harfleri toLowerCase ile doğru küçülmez; önce elle çevir.
  final d = ders.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
  const eslesmeler = <(List<String>, String)>[
    (['matematik', 'geometri'], '📐'),
    (['fizik'], '⚛️'),
    (['kimya'], '🧪'),
    (['biyoloji'], '🧬'),
    (['edebiyat', 'türkçe', 'turkce', 'dil ve anlatım'], '📖'),
    (['tarih', 'inkılap'], '📜'),
    (['coğrafya', 'cografya'], '🌍'),
    (['felsefe', 'psikoloji', 'sosyoloji', 'mantık'], '🤔'),
    (['din'], '🕌'),
    (['ingilizce', 'almanca', 'fransızca', 'arapça', 'english', 'yabancı dil'], '🌐'),
  ];
  for (final (anahtarlar, emoji) in eslesmeler) {
    if (anahtarlar.any(d.contains)) return emoji;
  }
  return '📘';
}

/// Gradyan arka planlı AppBar (çözüm ve geçmiş ekranları için).
PreferredSizeWidget gradyanAppBar(String baslik, {List<Widget>? actions}) {
  return AppBar(
    title: Text(
      baslik,
      style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
    ),
    iconTheme: const IconThemeData(color: Colors.white),
    actionsIconTheme: const IconThemeData(color: Colors.white),
    // Container boşken bile tüm alanı kaplar (DecoratedBox sıfır boyuta iner)
    flexibleSpace: Container(
      decoration: const BoxDecoration(gradient: Renk.gradyan),
    ),
    backgroundColor: Renk.mor,
    surfaceTintColor: Colors.transparent,
    actions: actions,
  );
}
