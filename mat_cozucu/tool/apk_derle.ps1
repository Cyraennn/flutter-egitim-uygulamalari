# Release APK derler ve proje kökündeki dist/ klasörüne kopyalar.
# Anahtar sırası: OPENROUTER_API_KEY ortam değişkeni, yoksa proje kökündeki
# .openrouter_anahtar dosyası (tek satır, sk-or-...). Dosya .gitignore'da.
# Model: -Model parametresi, yoksa AI_MODEL ortam değişkeni, yoksa ücretsiz model.
param([string]$Model = $(if ($env:AI_MODEL) { $env:AI_MODEL } else { 'nvidia/nemotron-3.5-super-vl:free' }))
$ErrorActionPreference = 'Stop'
$kok = Split-Path -Parent $PSScriptRoot
$anahtar = $env:OPENROUTER_API_KEY
$dosya = Join-Path $kok '.openrouter_anahtar'
if (-not $anahtar -and (Test-Path $dosya)) {
    $anahtar = (Get-Content $dosya -Raw).Trim()
}
# Google Gemini anahtarı: GEMINI_API_KEY ortam değişkeni, yoksa .google_anahtar dosyası.
$google = $env:GEMINI_API_KEY
$gDosya = Join-Path $kok '.google_anahtar'
if (-not $google -and (Test-Path $gDosya)) {
    $google = (Get-Content $gDosya -Raw).Trim()
}
if (-not $anahtar -and -not $google) {
    Write-Error "Anahtar bulunamadı. $gDosya veya $dosya dosyasına anahtarını tek satır olarak yaz."
}

Push-Location $kok
try {
    flutter build apk --release "--dart-define=OPENROUTER_API_KEY=$anahtar" "--dart-define=AI_MODEL=$Model" "--dart-define=GEMINI_API_KEY=$google"
    if ($LASTEXITCODE -ne 0) { throw "flutter build başarısız ($LASTEXITCODE)" }
} finally {
    Pop-Location
}

$hedefKlasor = Join-Path $kok 'dist'
New-Item -ItemType Directory -Force $hedefKlasor | Out-Null
$hedef = Join-Path $hedefKlasor 'CozBakalim.apk'
Copy-Item (Join-Path $kok 'build\app\outputs\flutter-apk\app-release.apk') $hedef -Force
Write-Host "Hazır: $hedef (model: $Model)"
