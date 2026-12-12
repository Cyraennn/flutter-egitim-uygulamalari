# Flutter AI Education Apps · Flutter Yapay Zekâ Eğitim Uygulamaları

Three AI-powered Android education apps built with Flutter. Each folder is an independent Flutter project.

> 🇹🇷 Türkçe açıklama aşağıda.

| App | Folder | What it does |
|---|---|---|
| **Çöz Bakalım** (Snap & Solve) | [`mat_cozucu`](mat_cozucu) | Snap a photo of any exam question, crop it, and get a step-by-step solution rendered on a grid-paper notebook UI — with LaTeX math and auto-drawn geometry figures. Keeps a solution history. |
| **İngilizce Asistanım** (English Tutor) | [`ingilizce_asistani`](ingilizce_asistani) | English speaking practice adapted to the learner's CEFR level: text chat, voice conversation (speech-to-text + TTS), role-play scenarios, vocabulary flashcards and homework help from a photo. |
| **YKS Asistanım** (Exam Prep Assistant) | [`yks_asistani`](yks_asistani) | Study assistant for Turkey's university entrance exam (TYT/AYT): photo/text Q&A, topic explanations, ÖSYM-style generated tests with net score and mistake tracking, chat with a PDF, and a voice tutor. |

## UI preview · Arayüz önizlemesi

| Çöz Bakalım | | İngilizce Asistanım | | YKS Asistanım | |
|:-:|:-:|:-:|:-:|:-:|:-:|
| <img src="docs/mockups/cz1.png" width="140"> | <img src="docs/mockups/cz2.png" width="140"> | <img src="docs/mockups/en1.png" width="140"> | <img src="docs/mockups/en2.png" width="140"> | <img src="docs/mockups/yks1.png" width="140"> | <img src="docs/mockups/yks2.png" width="140"> |
| Home | Step-by-step solution | Chat + corrections | Role-play scenarios | Test setup | Exam question |

<sub>Mockups recreated from each app's theme colors, texts and layout in the source code (<code>docs/mockups/kaynak.html</code>). · Görseller, kaynak koddaki tema renkleri, metinler ve yerleşime göre hazırlanmış arayüz çizimleridir.</sub>

## Highlights
- **LLM integration** via OpenRouter and Google Gemini (vision + text), with model fallback and JSON-repair for unreliable model output
- **No secrets in code** — API keys are injected at build time with `--dart-define`
- **Custom rendering**: LaTeX (`flutter_math_fork`), geometry figures drawn with `CustomPainter`, notebook-style UI
- **Voice**: `speech_to_text` + `flutter_tts`
- **Tests**: unit, widget and golden tests (`mat_cozucu/test`)

## Tech stack
Flutter · Dart 3 · OpenRouter / Gemini API · http · shared_preferences · image_picker · crop_your_image · pdfrx · speech_to_text · flutter_tts

## Run
```bash
cd <app_folder>
flutter pub get
flutter run --dart-define=OPENROUTER_API_KEY=sk-or-...
# Çöz Bakalım also accepts: --dart-define=GEMINI_API_KEY=...
flutter test
```
On Windows, `tool/apk_derle.ps1` builds a release APK into `dist/` (reads the key from an env var or the git-ignored `.openrouter_anahtar` file).

---

## 🇹🇷 Türkçe

Flutter ile yazılmış, yapay zekâ destekli üç Android eğitim uygulaması:

- **Çöz Bakalım** — Soru fotoğrafını kırpar, yapay zekâ ile kareli defter görünümünde adım adım çözer; formülleri LaTeX ile, geometri şekillerini otomatik çizer; geçmişi saklar.
- **İngilizce Asistanım** — CEFR seviyesine göre yazılı/sesli İngilizce konuşma pratiği, senaryolar, kelime kartları ve fotoğraftan ödev yardımı.
- **YKS Asistanım** — TYT/AYT için fotoğraflı/yazılı soru asistanı, konu anlatımı, ÖSYM tarzı test (net hesabı ve yanlış takibi), PDF ile sohbet ve sesli öğretmen.

API anahtarları koda yazılmaz; derlerken `--dart-define` ile verilir. Çalıştırma komutları yukarıdadır.
