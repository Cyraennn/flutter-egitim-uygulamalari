# Çöz Bakalım — Snap & Solve

<p><img src="../docs/mockups/cz1.png" width="230" alt="Home"> <img src="../docs/mockups/cz2.png" width="230" alt="Solution"></p>
<sub>UI mockup · arayüz çizimi</sub>

Photograph any exam question (math, physics, chemistry, literature, history, languages…), crop it, and get a step-by-step AI solution drawn on a grid-paper notebook.

**Features**
- Camera/gallery → crop → solve
- Step cards with LaTeX math (`flutter_math_fork`) and answer marked on the question
- Geometry figures drawn from model output with `CustomPainter`
- Solution history with subject emoji, share as image
- Gemini (vision) with OpenRouter fallback; robust JSON repair for model output

**Run**
```bash
flutter pub get
flutter run --dart-define=GEMINI_API_KEY=... --dart-define=OPENROUTER_API_KEY=sk-or-...
flutter test            # unit + widget + golden tests
```
Release APK (Windows): `tool/apk_derle.ps1` → `dist/`

🇹🇷 Soru fotoğrafını adım adım çözen, her dersi destekleyen yapay zekâ uygulaması.
