# Flutter Eğitim Uygulamaları

Yapay zekâ destekli üç Flutter (Android) eğitim uygulaması. Her klasör bağımsız bir Flutter projesidir.

| Uygulama | Klasör | Ne yapar |
|---|---|---|
| **Çöz Bakalım** | [`mat_cozucu`](mat_cozucu) | Soru fotoğrafını çekip kırpar, yapay zekâ ile kareli defter görünümünde adım adım çözer; geometri şekillerini çizer, geçmişi saklar. |
| **İngilizce Asistanım** | [`ingilizce_asistani`](ingilizce_asistani) | CEFR seviyesine göre sesli/yazılı İngilizce konuşma pratiği, kelime kartları, günlük hayat senaryoları ve fotoğraftan ödev yardımı. |
| **YKS Asistanım** | [`yks_asistani`](yks_asistani) | TYT/AYT için yazılı + fotoğraflı soru asistanı, konu anlatımları, ÖSYM tarzı test ve yanlış takibi, PDF'ten soru sorma, sesli öğretmen. |

## Teknolojiler
Flutter / Dart · OpenRouter ve Google Gemini API · speech_to_text · flutter_tts · image_picker · shared_preferences · pdfrx

## Çalıştırma
API anahtarı koda yazılmaz; derlerken `--dart-define` ile verilir:

```bash
cd <uygulama_klasoru>
flutter pub get
flutter run --dart-define=OPENROUTER_API_KEY=sk-or-...
# Çöz Bakalım ayrıca: --dart-define=GEMINI_API_KEY=...
```

Windows'ta her projede `tool/apk_derle.ps1` release APK'yı derleyip `dist/` klasörüne koyar
(anahtarı ortam değişkeninden ya da gitignore'daki `.openrouter_anahtar` dosyasından okur).
