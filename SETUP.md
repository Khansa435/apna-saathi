# Saathi — Setup & Status

Last updated: May 16, 2026, 11:50 PM Lahore

## What Saathi is

An offline, voice-first, bilingual (English/Urdu) mobile companion app for **Amber**, a 21-year-old woman in Lahore with intellectual and learning disabilities. Three pillars: **Learn**, **Do**, **Remember**. Powered by **Gemma 4 E2B** running on-device via **LiteRT-LM**. Target device: **Infinix X689B** (Android 11, mt6768 chip).

For full design rationale and Amber's profile, see `project_brief.md`. For the tech stack, see `saathi_tech_brief.md`.

## Repository layout

```
Gemma 4 good/
├── android/                    # Android scaffold from flutter create
├── assets/
│   ├── climate/                # Pakistan city monthly highs/lows JSON
│   ├── fonts/                  # Noto Nastaliq Urdu
│   └── melodies/               # Reserved for Sing the Lesson (v2)
├── lib/
│   ├── core/                   # theme, routing, providers, data utilities
│   ├── features/
│   │   ├── learn/              # Tell Me About advisor + (TBD) screen
│   │   ├── do/                 # What to Wear + Cook with Me (data) + Is This OK advisor
│   │   ├── remember/           # Yaad write-side (DiaryLogger + FileYaadRepository)
│   │   ├── home/
│   │   ├── onboarding/
│   │   └── settings/
│   ├── l10n/                   # ARB files for en + ur, generated localizations
│   ├── shared/                 # ThreeStepResponse, ThreeStepOutput widget
│   └── main.dart
├── mockups/                    # The 5 final mockup HTML files (visual targets)
├── test/                       # 6 test suites, 40 tests, all green
├── project_brief.md            # WHAT and WHY
├── saathi_tech_brief.md        # HOW (stack)
├── KICKOFF_MESSAGE.md          # Tomorrow's first message to Claude Code
└── SETUP.md                    # This file
```

## State as of pause (May 16, 11:50 PM)

### What's built and tested

- 600+ lines of clean Dart, **40 tests across 6 suites, all green**
- `flutter test`, `flutter analyze`, `flutter gen-l10n` all pass
- Home screen + 3-pillar navigation + language toggle with full RTL
- ARB localization for en + ur, Noto Nastaliq Urdu font bundled
- Do → What to Wear: screen, advisor, manual weather chips, DiaryLogger wired
- Cook with Me data layer (Recipe model + FileRecipeVault + RecipeVaultScreen) — screens for recorder and cook-through TBD
- Tell Me About advisor + Is This OK advisor — screens TBD
- Yaad write-side wired into main.dart via `Provider<DiaryLogger>` + `Provider<YaadRepository>`
- `minSdk = 26` in `android/app/build.gradle.kts` (flutter_gemma requires API 26+)
- Gradle 8.14 distribution already downloaded and extracted at `C:/Users/BiM/.gradle/wrapper/dists/gradle-8.14-all/`
- `android/` scaffold generated via `flutter create`

### Pre-staged on the laptop

- **Gemma 4 E2B model**: `C:/Users/BiM/Downloads/gemma-4-E2B-it.litertlm` (~2.59 GB, downloaded manually from Hugging Face). To be pushed to phone via `adb push <path> /data/local/tmp/llm/gemma-4-E2B-it.litertlm` instead of in-app download UX.
- **Hugging Face token**: not needed (model already downloaded).

### Blocked at pause (resolved by tomorrow)

- `flutter run -d 066943316K105241 -v` stalled twice during Gradle `assembleDebug`
- Java alive (~480 MB working set) but CPU climbed less than 0.5% per minute
- Likely slow Pakistani internet to `dl.google.com` or `repo.maven.apache.org`
- Pattern reproduced twice. Killed cleanly both times.

## Tomorrow's resume plan

### Step 1 — Open everything

1. Open VS Code on this folder.
2. Open a new terminal: `Ctrl + ` (backtick).
3. Run: `claude`
4. **Drag the `mockups/` folder into Claude Code's input.**
5. Paste the kickoff message from `KICKOFF_MESSAGE.md`.

### Step 2 — Retry smoke run

In Claude Code's prompt:

```
! C:/flutter/bin/flutter.bat run -d 066943316K105241 -v
```

Watch the verbose output stream live. Run in a separate PowerShell window every 5 minutes:

```powershell
Get-Process java -ErrorAction SilentlyContinue | Format-Table Id, ProcessName, CPU, WS
```

**Decision rule:** If Java CPU climbs less than 20 seconds per minute for 5 minutes straight, stop and tell Claude Code "stalled — add Aliyun + Tencent Maven mirrors to android/build.gradle.kts". Otherwise, keep waiting (first builds legitimately take 10–25 min).

### Step 3 — Push Gemma model to phone

After smoke run succeeds (app launches on Infinix):

```powershell
C:\Users\BiM\AppData\Local\Android\sdk\platform-tools\adb.exe -s 066943316K105241 shell mkdir -p /data/local/tmp/llm
C:\Users\BiM\AppData\Local\Android\sdk\platform-tools\adb.exe -s 066943316K105241 push "C:\Users\BiM\Downloads\gemma-4-E2B-it.litertlm" /data/local/tmp/llm/gemma-4-E2B-it.litertlm
```

This takes ~3–5 minutes over USB. Then Claude Code wires `flutter_gemma` to load from that path.

### Step 4 — Build the 5 features per mockups

See `KICKOFF_MESSAGE.md` for the day-by-day breakdown of features 1–5.

## v1 demo scope (locked May 16, 11:30 PM)

Build these 5 features, matching mockups in `mockups/`:

1. **Home** (`01-home.html`) — Language pill toggle (EN/UR), no mic, 3 colour-coded pillars. Language persists via `shared_preferences`.

2. **Learn → Tell Me About** (`02-learn-entry.html`, `03-learn-output.html`) — Camera Show (primary) + mic Tell (secondary). NO typing. Gemma 4 generates 3-step response. TTS reads each card aloud as it appears. Auto-logs to Yaad.

3. **Do → What to Wear** (`04-what-to-wear.html`) — Weather as 4 pictures (sun/cloud-sun/cloud/snowflake). Camera Show + mic Tell for clothing. NO typing. 3-step output in coral. Logs to Yaad.

4. **Remember → Yaad** (`05-yaad.html`) — Today's diary entries with pillar-coloured icons + per-entry volume icons. Auto-reads aloud on screen entry. "Ask Saathi anything" mic at bottom does voice query → substring search → spoken answer.

5. **"Say it again"** — Big filled pillar-coloured pill at the bottom of every 3-step output. Replays the full audio.

### Cuts (do NOT build for v1)

- Cook with Me recorder + cook-through (data layer stays as scaffolded)
- Is This OK? screen (advisor stays)
- Read with Me (Learn pillar)
- Sing the Lesson (Learn pillar)
- Cross-pillar "you saw this before" badge
- Semantic RAG voice query (substring search only)
- Caregiver onboarding flow (skip — start at language picker)
- App localization for new screens beyond what already exists
- Camera/vision IF Gemma vision fails on the mt6768 chip → fall back to voice-only, label camera as "coming soon"

### Demo video

Not part of dev work. Amber records her own usage afterwards.

## Behaviour rules (apply to ALL screens)

- **Voice-first.** Every feature must be fully usable without reading.
- **No failure states.** No red X marks, no "wrong," no scores, no retry-or-fail UI. Only "again" or "yes" or "let's try together."
- **Adult tone.** No cartoon mascots, no kid colours, no Comic Sans. Calm warm aesthetic.
- **Predictability.** Same gesture always does the same thing.
- **One thing per screen.**
- **"Say it again" always one tap away on every screen with voice output.**
- **Fully offline.** No internet calls in user-facing flow.
- **Bilingual.** Locale toggle flips both UI text and voice output. Urdu = full RTL.
- **All data on-device.** No cloud, no telemetry, no analytics.
- **The 3-step output is the default answer shape.**
- **Audio cap: 30 seconds per request.** Enforced at the record layer.

## Critical risks for tomorrow

| Risk | Likelihood | Mitigation |
|---|---|---|
| Gradle download stalls again | Medium | Add Aliyun + Tencent Maven mirrors fallback |
| Gemma 4 fails to load on mt6768 chip | Low-Medium | Bridge to Ollama on laptop via `adb reverse` port forwarding (~2 hr fallback) |
| Urdu ASR accuracy via Gemma is poor | Medium | Demo in English primarily, mention Urdu polish in v2 |
| Camera/Gemma vision unreliable on this device | Medium | Disable camera button gracefully, voice-only fallback |
| Long-running flutter run hangs Claude Code's terminal | Done before — high if using Claude Code's built-in shell | ALWAYS run `flutter run` via the `!` prefix in PowerShell |

## Quick reference

**Device ID:** `066943316K105241` (Infinix X689B, Android 11)

**Run commands** (use `!` prefix in Claude Code for live output):
```
! C:/flutter/bin/flutter.bat run -d 066943316K105241 -v
! C:/flutter/bin/flutter.bat test
! C:/flutter/bin/flutter.bat analyze
! C:/flutter/bin/flutter.bat clean
```

**adb commands** (in separate PowerShell):
```
C:\Users\BiM\AppData\Local\Android\sdk\platform-tools\adb.exe devices
C:\Users\BiM\AppData\Local\Android\sdk\platform-tools\adb.exe -s 066943316K105241 shell <cmd>
```

**Process check** (in separate PowerShell):
```
Get-Process java -ErrorAction SilentlyContinue | Format-Table Id, ProcessName, CPU, WS
```

**Process kill** (in separate PowerShell, if anything stalls):
```
Get-Process java -ErrorAction SilentlyContinue | Stop-Process -Force
Get-Process gradle -ErrorAction SilentlyContinue | Stop-Process -Force
```

## Files in this folder you should know about

- `project_brief.md` — design philosophy, Amber's profile, full feature spec for v2
- `saathi_tech_brief.md` — full tech stack with all packages
- `KICKOFF_MESSAGE.md` — exact paste for tomorrow's first Claude Code session
- `mockups/01-home.html` through `mockups/05-yaad.html` — 5 visual targets for v1 demo
- `pubspec.yaml` — dependency list (already correct)
- `lib/` — all existing code (40 tests green)
- `test/` — all 6 test suites

## TL;DR for tomorrow morning

1. Open VS Code → open this folder → new terminal → `claude`
2. Drag `mockups/` folder into Claude Code's input
3. Paste contents of `KICKOFF_MESSAGE.md`
4. Wait for Claude Code to confirm it's read everything
5. Run `! C:/flutter/bin/flutter.bat run -d 066943316K105241 -v`
6. Watch verbose output. Check Java CPU every 5 min from PowerShell.
7. When smoke run succeeds → push Gemma model to phone via adb → start building features

Saathi ships tomorrow + Friday. Get some sleep. 🌙
