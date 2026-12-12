import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

import '../models/cozum.dart';

/// Kullanıcıya gösterilecek Türkçe hata.
class CozumHatasi implements Exception {
  final String mesaj;
  const CozumHatasi(this.mesaj);
  @override
  String toString() => mesaj;
}

/// Geçici sorun (yoğunluk, dolan hak, yavaşlık): sıradaki model denenir.
class _Yogun implements Exception {
  final CozumHatasi hata;
  const _Yogun(this.hata);
}

class AiServisi {
  // Anahtar koda yazılmaz; çalıştırırken verilir:
  // flutter run --dart-define=OPENROUTER_API_KEY=sk-or-...
  static const _anahtar = String.fromEnvironment('OPENROUTER_API_KEY');
  static const _model = String.fromEnvironment(
    'AI_MODEL',
    defaultValue: 'google/gemini-3.8-flash',
  );

  /// Ana model hata verirse (yoğunluk, kapalı sağlayıcı vb.) OpenRouter'ın
  /// sırayla deneyeceği yedekler. Virgülle ayrılır, sıra önemlidir:
  /// --dart-define=AI_YEDEK_MODELLER=a/b:free,c/d:free
  static const _yedekler = String.fromEnvironment(
    'AI_YEDEK_MODELLER',
    defaultValue: 'minimax/minimax-m3.1-flash:free,nvidia/nemotron-3.5-super-vl:free,google/gemma-4-31b-it:free',
  );

  /// Ana model başta, tekrarlar atılmış, en fazla 3 model
  /// (OpenRouter `models` listesinde fazlasını kabul etmeyebilir).
  static final List<String> _modeller = {
    _model,
    ..._yedekler.split(',').map((m) => m.trim()).where((m) => m.isNotEmpty),
  }.take(3).toList();

  static final _adres = Uri.parse(
    'https://openrouter.ai/api/v1/chat/completions',
  );

  /// Google AI Studio ücretsiz anahtarı. Her Gemini modelinin günlük hakkı
  /// ayrıdır; sırayla denenir, hepsi doluysa OpenRouter'a geçilir.
  static const _googleAnahtar = String.fromEnvironment('GEMINI_API_KEY');
  static const _googleModelleri = String.fromEnvironment(
    'GEMINI_MODELLER',
    defaultValue: 'gemini-3.8-flash,gemini-flash-lite-latest,gemini-3.5-flash',
  );
  static final _googleAdres = Uri.parse(
    'https://generativelanguage.googleapis.com/v1beta/openai/chat/completions',
  );

  /// Denenecek sıra: (adres, anahtar, model alanı, bekleme süresi).
  static final List<(Uri, String, Map<String, Object>, Duration)> _sira = [
    if (_googleAnahtar.isNotEmpty)
      for (final m in _googleModelleri.split(','))
        if (m.trim().isNotEmpty)
          (
            _googleAdres,
            _googleAnahtar,
            {'model': m.trim()},
            const Duration(seconds: 45),
          ),
    if (_anahtar.isNotEmpty)
      // İlki hata verirse OpenRouter sıradakine kendisi geçer.
      (_adres, _anahtar, {'models': _modeller}, const Duration(seconds: 90)),
  ];

  /// Uygulamanın "öğretmen kişiliği": çözümün dili ve ayrıntı düzeyi.
  ///
  /// TODO(sen): Bu metni kendi isteğine göre düzenle. Düşünmen gerekenler:
  ///  - Hangi sınıf seviyesine hitap edilsin? (ortaokul / lise / üniversite)
  ///  - Adımlar ne kadar ayrıntılı olsun? Her işlem mi, sadece önemli adımlar mı?
  ///  - Fotoğrafta birden fazla soru varsa: hepsini mi çözsün, ilkini mi?
  ///  - Soru okunamıyorsa ne desin?
  static const cozumUslubu = '''
Lise öğrencisine anlatan, her dersi bilen sabırlı bir öğretmen gibi çöz.
Her adımda ne yaptığını ve nedenini kısa bir cümleyle açıkla.
Sayısal derslerde işlemleri tek tek göster; sözel derslerde bilgiyi,
çıkarımı ve gerekirse yanlış şıkların neden elendiğini anlat.
''';

  // JSON şeması sabit kalmalı; ekran bu alanlara göre çiziliyor.
  static const _formatKurali = r'''
Sana herhangi bir dersten (matematik, geometri, fizik, kimya, biyoloji,
Türkçe, edebiyat, tarih, coğrafya, felsefe, din kültürü, İngilizce ve diğer
yabancı diller vb.) bir sorunun fotoğrafı verilecek. Soruyu oku, hangi derse
ait olduğunu belirle ve çöz. Test sorusuysa doğru şıkkı bul.
YALNIZCA aşağıdaki biçimde geçerli bir JSON döndür, başka hiçbir şey yazma:
{
  "ders": "dersin kısa Türkçe adı, ör. Fizik, Tarih, İngilizce",
  "soru": "sorunun kısa hali; formül/sembol kısımları $...$ içinde LaTeX, gerisi düz yazı",
  "adimlar": [
    {"aciklama": "Türkçe kısa açıklama (LaTeX YOK, düz metin)", "ifade": "varsa formül/işlem, LaTeX, $ işareti kullanmadan; yoksa boş"}
  ],
  "sonuc": "kısa son cevap; düz yazı, formül varsa $...$ içinde LaTeX. Test sorusuysa şık harfiyle başla, ör. B) 1923",
  "sekil": null
}
"sekil" YALNIZCA soruda bir geometri şekli (üçgen, dörtgen, çember, açı,
doğru parçaları vb.) varsa doldurulur; diğer tüm sorularda null olur.
Şekli temiz bir çizim olarak yeniden kurup ÇÖZÜMÜ ÜSTÜNE İŞLE:
"sekil": {
  "noktalar": [{"ad": "A", "konum": [y, x]}],
  "kenarlar": [{"uc": ["A", "B"], "metin": "6", "cevap": false, "yardimci": false}],
  "acilar": [{"kose": "B", "kollar": ["A", "C"], "metin": "70°", "cevap": false, "dik": false}],
  "cemberler": [{"merkez": "O", "yaricap": 3, "metin": "r = 3", "cevap": false}]
}
Kurallar:
- "konum": noktanın FOTOĞRAFTAKİ yeri; [y, x] sırasıyla, 0-1000 aralığına
  ölçeklenmiş tam sayılar ([0, 0] sol üst köşe, [1000, 1000] sağ alt köşe).
  Şekli fotoğraftakinin aynısı olacak biçimde kopyala. Fotoğrafta olmayıp
  çözüm için eklediğin noktaların (ör. yükseklik ayağı H) yerini, fotoğraftaki
  şekle göre olması gereken yere hesapla.
- Sorudaki tüm noktaları ve kenarları çiz. Soruda verilen değerleri "cevap": false
  ile yaz. Çözümde bulduğun değerleri (sorulan bilinmeyen ve önemli ara
  sonuçlar) "cevap": true ile yaz; sorulan bilinmeyenin metni "x = 40°" gibi olsun.
- Çözüm için çizdiğin yükseklik, köşegen gibi çizgiler "yardimci": true olur
  (yeni noktası gerekirse "noktalar"a ekle, ör. H).
- Dik açılarda "dik": true kullan. Değeri yazılmayan kenar/açı için "metin": "".
- "metin" kısa düz yazıdır; LaTeX ve $ KULLANMA (° ve √ karakterleri serbest).
JSON metinlerinde her LaTeX ters bölüsünü İKİ KEZ yaz (ör. "40^\\circ", "\\frac{1}{2}").
Açıklamalar Türkçe olmalı (yabancı dil sorularında gerekli kelimeler asıl dilinde kalabilir).
"ifade" alanını sadece formül, denklem veya kimyasal tepkime için kullan; sözel derslerde boş bırak.
Kimyasal formülleri LaTeX ile yaz (ör. H_2O, \rightarrow); \ce komutu KULLANMA.
Fotoğrafta çözülebilir bir soru yoksa veya okunamıyorsa:
{"hata": "nedenini anlatan kısa Türkçe cümle"}
''';

  Future<Cozum> coz(Uint8List fotograf) async {
    if (_sira.isEmpty) {
      throw const CozumHatasi(
        'API anahtarı bulunamadı. Uygulamayı --dart-define=GEMINI_API_KEY=... veya OPENROUTER_API_KEY=... ile derle.',
      );
    }
    final (base64Foto, oran) = await compute(_kucult, fotograf);

    // Model bazen bozuk JSON döndürebilir; bir kez daha deneriz.
    for (var deneme = 1; deneme <= 2; deneme++) {
      final metin = await _iste(base64Foto);
      try {
        final json = jsonDecode(
          latexKacisOnar(_jsonAyikla(metin)),
        ) as Map<String, dynamic>;
        if (json['hata'] != null) throw CozumHatasi(json['hata'].toString());
        konumlariCevir(json['sekil'], oran);
        return Cozum.fromJson(json);
      } on CozumHatasi {
        rethrow;
      } catch (_) {
        if (deneme == 2) {
          throw const CozumHatasi('Çözüm okunamadı, lütfen tekrar dene.');
        }
      }
    }
    throw const CozumHatasi('Beklenmeyen hata.');
  }

  /// Sıradaki her sağlayıcı/modeli dener; ilk başarılı cevabı döndürür.
  Future<String> _iste(String base64Foto, {bool tekrar = false}) async {
    var sonHata = const CozumHatasi('Beklenmeyen hata.');
    var yogunluk = false;
    for (final (adres, anahtar, modelAlani, sure) in _sira) {
      try {
        return await _tekIstek(adres, anahtar, modelAlani, sure, base64Foto);
      } on _Yogun catch (e) {
        yogunluk = true;
        sonHata = e.hata;
      } on CozumHatasi catch (e) {
        sonHata = e;
      }
    }
    if (yogunluk && !tekrar) {
      // Hepsi yoğunsa: kısa bekleyip tüm sırayı bir kez daha dene.
      await Future.delayed(const Duration(seconds: 3));
      return _iste(base64Foto, tekrar: true);
    }
    throw sonHata;
  }

  Future<String> _tekIstek(
    Uri adres,
    String anahtar,
    Map<String, Object> modelAlani,
    Duration sure,
    String base64Foto,
  ) async {
    final http.Response yanit;
    try {
      yanit = await http
          .post(
            adres,
            headers: {
              'Authorization': 'Bearer $anahtar',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              ...modelAlani,
              // Gemini düşünürken de token harcar; pay bırakıyoruz.
              'max_tokens': 8000,
              'response_format': {'type': 'json_object'},
              'messages': [
                {'role': 'system', 'content': '$cozumUslubu\n$_formatKurali'},
                {
                  'role': 'user',
                  'content': [
                    {
                      'type': 'image_url',
                      'image_url': {
                        'url': 'data:image/jpeg;base64,$base64Foto',
                      },
                    },
                    {'type': 'text', 'text': 'Bu soruyu adım adım çöz.'},
                  ],
                },
              ],
            }),
          )
          .timeout(sure);
    } on TimeoutException {
      // Model çok yavaş: sıradakine geçilsin.
      throw const _Yogun(CozumHatasi('Sunucu çok yavaş, tekrar dene.'));
    } catch (_) {
      throw const CozumHatasi('Bağlantı kurulamadı. İnternetini kontrol et.');
    }

    if (yanit.statusCode == 401 || yanit.statusCode == 403) {
      throw const CozumHatasi('API anahtarı geçersiz.');
    }
    if (yanit.statusCode == 402) {
      throw const CozumHatasi(
        'OpenRouter kredin bitmiş. openrouter.ai/credits adresinden yükleyebilirsin.',
      );
    }
    if (yanit.statusCode == 429 || yanit.statusCode >= 500) {
      // Günlük hak doldu ya da model yoğun: sıradakine geçilsin.
      throw const _Yogun(
        CozumHatasi('Çok fazla istek gönderildi, biraz bekleyip tekrar dene.'),
      );
    }
    if (yanit.statusCode != 200) {
      throw CozumHatasi('Sunucu hatası (${yanit.statusCode}).');
    }
    final govde = jsonDecode(utf8.decode(yanit.bodyBytes));
    return govde['choices'][0]['message']['content'] as String;
  }

  /// Model LaTeX'i JSON içinde tek ters bölüyle yazabiliyor ("40^\circ").
  /// `\c` geçersiz kaçış olduğu için okuma çöker; `\frac`, `\times` ise
  /// geçerli kaçış (\f, \t) sanılıp sessizce bozulur. Harflerle süren tek
  /// ters bölüyü LaTeX komutu sayıp ikiye katlarız; doğru yazılmış `\\`
  /// çiftlerine ve `\uXXXX` kodlarına dokunmayız.
  @visibleForTesting
  static String latexKacisOnar(String metin) => metin.replaceAllMapped(
    RegExp(r'\\\\|\\(?!u[0-9a-fA-F]{4})(?=[a-zA-Z]{2})|\\(?=[^"\\/bfnrtu])'),
    (m) => m[0] == r'\\' ? m[0]! : r'\\',
  );

  /// Şekil noktalarını fotoğraftaki `konum: [y, x]` (0-1000) değerinden
  /// matematik koordinatına (y yukarı) çevirir. 0-1000 iki eksende ayrı
  /// ölçeklendiği için x'i fotoğrafın en/boy [oran]ıyla düzeltiriz; yoksa
  /// kare olmayan fotoğrafta şekil basık çıkar, açılar bozulur.
  @visibleForTesting
  static void konumlariCevir(Object? sekil, double oran) {
    if (sekil is! Map || sekil['noktalar'] is! List) return;
    for (final n in (sekil['noktalar'] as List).whereType<Map>()) {
      final k = n['konum'];
      if (k is! List || k.length < 2 || k[0] is! num || k[1] is! num) continue;
      n['x'] = (k[1] as num) * oran;
      n['y'] = -(k[0] as num);
    }
  }

  /// Model JSON'u ```json ... ``` içine sararsa ayıklar.
  static String _jsonAyikla(String metin) {
    final bas = metin.indexOf('{');
    final son = metin.lastIndexOf('}');
    if (bas < 0 || son <= bas) return metin;
    return metin.substring(bas, son + 1);
  }

  /// Fotoğrafı en fazla 1600 px'e küçültüp JPEG base64 yapar (ayrı isolate'ta).
  /// Yanında fotoğrafın genişlik/yükseklik oranını da döndürür.
  static (String, double) _kucult(Uint8List bytes) {
    final resim = img.decodeImage(bytes);
    if (resim == null) return (base64Encode(bytes), 1);
    final kucuk = (resim.width > 1600 || resim.height > 1600)
        ? img.copyResize(
            resim,
            width: resim.width >= resim.height ? 1600 : null,
            height: resim.height > resim.width ? 1600 : null,
          )
        : resim;
    return (
      base64Encode(img.encodeJpg(kucuk, quality: 85)),
      kucuk.width / kucuk.height,
    );
  }
}
