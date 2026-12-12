# Flutter AI Education Apps · Flutter Yapay Zekâ Eğitim Uygulamaları

Three AI-powered Android education apps I built with Flutter. Each app lives in its own repository.

Flutter ile geliştirdiğim, yapay zekâ destekli üç Android eğitim uygulaması. Her uygulamanın kendi deposu var.

<img src="docs/mockups/onizleme.png" alt="Çöz Bakalım, İngilizce Asistanım ve YKS Asistanım arayüzleri">

| | App | What it does · Ne yapar |
|:-:|---|---|
| <img src="docs/mockups/cz1.png" width="90"> | **[Çöz Bakalım](https://github.com/Cyraennn/coz-bakalim)**<br>Snap & Solve | Photo of any exam question → step-by-step AI solution on a notebook-style UI, with LaTeX math and auto-drawn geometry figures.<br>Soru fotoğrafını adım adım çözer; formül ve geometri şekli çizer. |
| <img src="docs/mockups/en1.png" width="90"> | **[İngilizce Asistanım](https://github.com/Cyraennn/ingilizce-asistanim)**<br>English Tutor | CEFR-adapted English practice: chat with corrections, voice conversation, role-play scenarios, flashcards, homework help.<br>Seviyeye göre yazılı/sesli İngilizce pratik, senaryolar, kelime kartları. |
| <img src="docs/mockups/yks1.png" width="90"> | **[YKS Asistanım](https://github.com/Cyraennn/yks-asistanim)**<br>Exam Prep | TYT/AYT assistant: photo/text Q&A, topic lessons, ÖSYM-style tests with net score, chat with PDF, voice tutor.<br>Soru asistanı, konu anlatımı, net hesaplı test, PDF ve sesli öğretmen. |

## Common stack · Ortak teknolojiler
Flutter · Dart 3 · OpenRouter / Google Gemini (vision + text) · speech_to_text · flutter_tts · shared_preferences · image_picker

- API keys are never committed — injected at build time with `--dart-define`
- Unit, widget and golden tests

<sub>Images are UI mockups recreated from each app's source code. · Görseller, uygulamaların kaynak kodundaki tasarıma göre hazırlanmış arayüz çizimleridir.</sub>
