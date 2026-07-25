# Saathi — Setup & Submission Notes

**Submission to The Gemma 4 Good Hackathon** (Kaggle × Google DeepMind, April 2 – May 18, 2026)

An offline, voice-first, bilingual (English / Urdu) Android companion app for adults with
intellectual and learning disabilities. Every inference runs **on-device** on **Gemma 4 E2B**
via **Google AI Edge LiteRT-LM**. There are no network calls in the user-facing flow: no
cloud, no telemetry, no analytics, and no data leaves the phone.

The app is organised around three pillars — **Learn**, **Do**, **Remember** — and its default
answer shape is three short, plain-language steps, spoken aloud.

---

## Track alignment

| Track | Fit |
|---|---|
| **Impact — Digital Equity & Inclusivity** | Primary. The intended user is an Urdu-speaking adult with an intellectual disability who cannot reliably read. Every feature is operable by voice and image alone, and the interface is designed around comprehension rather than literacy. |
| **Special Technology — Google AI Edge / LiteRT** | Strong. The entire inference path is LiteRT-LM with the GPU backend, loading a `.litertlm` Gemma 4 E2B checkpoint through `flutter_gemma`. |
| **Special Technology — resource-constrained hardware** | Strong. Verified end to end on an Infinix X689B: a budget Android 11 handset on a MediaTek mt6768, not a flagship. This is the class of device the intended user actually owns. |
| **Main Track** | Secondary. |

The hackathon's stated emphasis is AI for environments defined by low connectivity, strict
privacy needs, and limited infrastructure. All three apply here: a disability-support tool
handles sensitive personal information, the user is not in a position to consent meaningfully
to cloud processing, and the target device is entry-level. Running Gemma 4 locally is not a
technical flourish in this project — it is what makes the product acceptable to ship.

## How Gemma 4 is used

Three distinct inference paths, all through one on-device model:

1. **Text → three steps.** A spoken question is transcribed on-device and answered as exactly
   three plain sentences.
2. **Vision → three steps.** The user photographs something and asks about it. The model
   receives the image and the question together and answers in the same three-sentence shape.
3. **Task → three ordered steps.** A task is decomposed into three sequential actions to
   perform, used by the "Do it with Me" walkthrough.

All three share one prompt discipline: exactly three sentences, one per line, vocabulary a
child could follow, no greetings or list markers. Both English and Urdu prompt templates are
maintained, with Urdu authored in Unicode logical order. Model output is coerced into exactly
three cards — extra sentences truncated, short output padded from a localized fallback — so
the UI can never present a broken or empty answer. This matters more than it sounds: the
product rule is that the user must never encounter a failure state.

## Requirements

| | |
|---|---|
| Flutter | Dart SDK `>=3.8.0 <4.0.0` |
| Android | `minSdk 26` (required by `flutter_gemma`) |
| Device | A physical Android device. The emulator has no usable GPU backend for LiteRT-LM. |
| Storage | ~3 GB free on the device for the model file |

Reference device: Infinix X689B, Android 11, MediaTek mt6768, GPU backend.

## Repository layout

```
.
├── android/                 # Android host project (minSdk raised to 26)
├── lib/
│   ├── core/                # theme, routing, providers, settings repository
│   ├── features/
│   │   ├── home/            # pillar navigation + language toggle
│   │   ├── onboarding/      # language picker, name entry
│   │   ├── learn/
│   │   │   └── tell_me_about/   # GemmaService, ASR, TTS, camera, screen
│   │   ├── do/
│   │   │   └── task_helper/     # ordered-step task walkthrough
│   │   ├── remember/        # diary logger + file-backed repository
│   │   ├── settings/
│   │   ├── shared/          # pillar scaffold
│   │   └── dev/             # Gemma smoke-test screen
│   ├── l10n/                # app_en.arb / app_ur.arb + generated localizations
│   ├── shared/              # ThreeStepResponse model
│   └── main.dart
├── test/                    # unit tests for ThreeStepResponse
├── l10n.yaml
└── pubspec.yaml
```

## Setup

### 1. Dependencies and localizations

```bash
flutter pub get
flutter gen-l10n
```

`flutter gen-l10n` regenerates `lib/l10n/app_localizations*.dart` from the ARB files. Run it
after any string change.

> `pubspec.yaml` carries a `dependency_overrides` entry pinning `record_linux: ^1.0.0`. This is
> deliberate — the resolved `record_linux 0.7.2` is built against an older platform interface
> and fails the Dart kernel compile of the federated plugin graph. The project targets Android
> only, so bumping the unused Linux implementation is safe.

### 2. Obtain the model

Download `gemma-4-E2B-it.litertlm` (~2.6 GB) from Hugging Face or Kaggle. This file is **not**
committed to the repository.

### 3. Push the model to the device

`GemmaService` loads from the app's external files directory, so the file must be placed there
and named exactly `gemma-4-E2B-it.litertlm`:

```bash
adb devices                      # confirm the device is attached
adb shell mkdir -p /sdcard/Android/data/com.example.saathi/files
adb push gemma-4-E2B-it.litertlm /sdcard/Android/data/com.example.saathi/files/
```

Transfer takes roughly 3–5 minutes over USB. Installing the APK first creates the target
directory automatically.

### 4. Run

```bash
flutter run
```

First load takes roughly 29 seconds on the reference device. The model is held for the process
lifetime and is not disposed on navigation, so that cost is paid once per session. A
"Preparing Saathi…" indicator is shown while `GemmaState` is `loading`.

### 5. Verify

The **Gemma smoke test** screen (`lib/features/dev/gemma_smoke_test_screen.dart`) exercises the
model end to end and is the fastest way to confirm the model file, path, and backend are
correct before touching feature screens. Reviewers reproducing the build should start here.

```bash
flutter analyze
flutter test
```

## Engineering notes on the LiteRT-LM integration

`lib/features/learn/tell_me_about/gemma_service.dart` is a process-lifetime singleton wrapping
`flutter_gemma 0.15.2`. Most of what is non-obvious about running Gemma 4 on a mid-range
Android GPU is encoded there:

- **Text and vision are separate engine configurations.** The first image request tears the
  model down and rebuilds it with `supportImage: true`. The *model* must be closed, not just
  the chat — `getActiveModel` keys its instance-reuse branch on spec name alone and will
  otherwise return the cached text-only engine (`max_num_images: 0`), which segfaults when
  handed an image.
- **A monotonic load token guards against races.** If a vision reload supersedes an in-flight
  text preload, the stale load discards its result instead of overwriting the newer model.
- **Close the chat session before opening a new one.** A second `createChat()` on the same
  model inherits stale native LiteRT-LM session state and returns truncated output.
- **Never pass raw image bytes.** Route them through `ImageProcessor.processImage`, or the
  vision encoder degenerates into repeating text patterns.
- **`ThinkingResponse` chunks are discarded** so reasoning traces cannot leak into user-facing
  text. Only `TextResponse` tokens are accumulated.
- Generation is serialised behind a `_generating` flag, and every failure path resolves to a
  localized fallback rather than throwing.

## Design rules

These apply to every screen and explain several otherwise-odd choices:

- **Voice-first.** Every feature is usable without reading.
- **No failure states.** No error marks, no scores, no retry-or-fail UI.
- **Adult tone.** No mascots, no childish palette. The user is an adult.
- **Predictability.** The same gesture always does the same thing.
- **One thing per screen.**
- **"Say it again"** is one tap away wherever there is voice output.
- **Fully offline** in the user-facing flow.
- **Bilingual.** The locale toggle flips UI text and voice output together; Urdu is full RTL.
- **Audio capped at 30 seconds per request**, enforced at the record layer.

## Known limitations

- Urdu ASR accuracy is weaker than English; `speech_to_text` is configured for English
  recognition in this pass. Urdu output (TTS and model text) is fully supported.
- Vision reliability varies by device GPU. The camera path degrades to voice-only rather than
  failing hard.
- The Noto Nastaliq Urdu font is not bundled; the app falls back to the platform Urdu font. The
  `fonts:` block in `pubspec.yaml` is commented out and ready to enable once the `.ttf` files
  are added under `assets/fonts/`.
- One test suite covers `ThreeStepResponse`. Coverage of the service layer is thin — the
  Gemma paths were validated manually on hardware via the smoke-test screen.

## Licence

Released under the **Apache License 2.0**, per the hackathon's submission terms.
