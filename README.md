# 🧠 Smart Notes App — AI-Powered (Gemini)

Beautiful, AI-powered notes app built with **Flutter**, **MVVM architecture**, **Provider**, **Hive**, **Google Gemini AI**, and voice input/output.

---

## ✨ Features

- 📝 Create, edit, delete, pin, color-tag notes (local storage via Hive — works offline)
- 🤖 **AI features (Gemini)**:
  - Auto-generate title from content
  - Summarize long notes in 2–3 lines
  - Fix grammar & spelling
  - Expand short notes into full paragraphs
  - Auto-suggest tags
- 🎙️ **Voice dictation** — speak and it types your note (`speech_to_text`)
- 🔊 **Read aloud** — app reads your note back to you (`flutter_tts`)
- 🔍 Search & sort notes (newest/oldest/A–Z)
- 🌗 Light / Dark theme toggle (persisted)
- 🎨 Soft pastel color tags per note, smooth animations (`flutter_animate`)
- 🏗️ Clean **MVVM** architecture

---

## 📂 Project Structure

```
lib/
├── core/theme/app_theme.dart        # Colors, gradients, ThemeData (light/dark)
├── models/
│   ├── note_model.dart              # NoteModel (Hive object) + NoteColor enum
│   └── note_model.g.dart            # Hive TypeAdapters (hand-written, see note below)
├── services/
│   ├── hive_service.dart            # Local DB CRUD
│   ├── gemini_service.dart          # All Gemini AI calls
│   └── voice_service.dart           # speech_to_text + flutter_tts wrapper
├── viewmodels/
│   ├── notes_viewmodel.dart         # Notes list, search, sort, CRUD
│   ├── note_editor_viewmodel.dart   # Single note editing + AI + voice state
│   └── theme_viewmodel.dart         # Dark/light mode
├── views/
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── home_screen.dart
│   │   └── note_editor_screen.dart
│   └── widgets/
│       ├── note_card.dart
│       ├── ai_action_chip.dart
│       ├── color_picker_row.dart
│       └── empty_notes_view.dart
├── utils/constants.dart             # ⚠️ Put your Gemini API key here
└── main.dart
```

---

## 🚀 Setup Instructions (Step-by-Step)

### 1. Naya Flutter project banayein (ya yeh files copy karein)

Agar aapke paas already empty Flutter project nahi hai:

```bash
flutter create smart_notes_app
cd smart_notes_app
```

Phir is folder ke `lib/`, `pubspec.yaml` ko apne project mein copy/replace kar dein.

### 2. Dependencies install karein

```bash
flutter pub get
```

### 3. ⚠️ Gemini API Key add karein (ZAROORI)

1. Yahan se free API key lein: **https://aistudio.google.com/app/apikey**
2. `lib/utils/constants.dart` file kholein
3. `YOUR_GEMINI_API_KEY_HERE` ko apni actual key se replace karein:

```dart
static const String geminiApiKey = '...your_actual_key_here';
```

> ⚠️ **Security note:** Production app ke liye key ko hardcode na karein — `--dart-define` ya backend proxy use karein, taaki compiled app mein key expose na ho. Learning/personal use ke liye yeh tarika theek hai.

### 4. Hive adapters (already included — but if you change NoteModel)

Maine `note_model.g.dart` already hand-write karke de diya hai, isliye **build_runner run kiye bina** bhi project chalega.

Agar aap future mein `note_model.dart` mein naye fields add karte hain, tab regenerate karein:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 5. Android permissions (voice ke liye)

`android/app/src/main/AndroidManifest.xml` mein (jo `flutter create` se generate hota hai) yeh permissions add karein — reference file dekhin: `android/app/src/main/AndroidManifest_REFERENCE.xml`

Important additions:
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<queries>
    <intent>
        <action android:name="android.speech.RecognitionService" />
    </intent>
</queries>
```

Also set **minSdkVersion 23+** in `android/app/build.gradle` (speech_to_text aur flutter_tts requirement):
```gradle
defaultConfig {
    minSdkVersion 23
    ...
}
```

### 6. iOS permissions (agar iOS pe bhi chalana hai)

`ios/Runner/Info.plist` mein add karein — reference: `ios_Info_REFERENCE.plist`
```xml
<key>NSMicrophoneUsageDescription</key>
<string>Smart Notes needs microphone access so you can dictate notes by voice.</string>
<key>NSSpeechRecognitionUsageDescription</key>
<string>Smart Notes uses speech recognition to convert your voice into note text.</string>
```

### 7. Run the app 🎉

```bash
flutter run
```

---

## 🤖 AI Features — Kaise Kaam Karta Hai

Editor screen mein note likhne ke baad, bottom toolbar mein yeh AI buttons milenge:

| Button | Kya karta hai |
|---|---|
| **Title** | Content padh kar automatic short title bana deta hai |
| **Summarize** | 2-3 lines ka summary generate karta hai (title ke neeche dikhta hai) |
| **Fix grammar** | Spelling/grammar mistakes fix karta hai |
| **Expand** | Chhote/bullet notes ko detailed paragraph banata hai |
| **Tags** | Content se relevant tags suggest karta hai (#work, #idea, etc) |

Sab kuch `lib/services/gemini_service.dart` mein hai — agar aapko naya AI feature add karna ho, ek naya method wahan likhin, jaise existing methods (`summarize`, `fixGrammar`, etc.) ka pattern follow karke.

## 🎙️ Voice Features

- Editor screen ke **bottom-right mic button** par tap karke bolna start karein — text automatically content field mein type ho jayega.
- **Top-right speaker icon** se note ko sunaya jata hai (text-to-speech).

---

## 🎨 Customizing the Look

Sara design `lib/core/theme/app_theme.dart` mein centralized hai:
- `AppColors.primary` / `AppColors.accent` — brand colors badlein
- `AppColors.noteColorsLight` / `noteColorsDark` — note color tags badlein
- Font: `GoogleFonts.poppins(...)` ko kisi bhi Google Font se replace kar sakte hain

---

## 🛠️ Tech Stack

| Package | Use |
|---|---|
| `provider` | State management (MVVM) |
| `hive` + `hive_flutter` | Local offline database |
| `google_generative_ai` | Gemini AI integration |
| `speech_to_text` | Voice-to-text dictation |
| `flutter_tts` | Text-to-speech (read notes aloud) |
| `google_fonts` | Poppins font |
| `flutter_animate` | Smooth UI animations |
| `intl` | Date formatting |
| `uuid` | Unique note IDs |
| `shared_preferences` | Persist theme choice |

---

## 📌 Notes / Known Limitations

- Gemini free-tier API has rate limits — agar "AI request failed" error aaye, thoda wait karke retry karein.
- `speech_to_text` ka accuracy device/OS ke microphone aur internet connection par depend karta hai.
- Yeh app currently single-user, fully local hai — koi cloud sync nahi hai (chahe to Firebase add kiya ja sakta hai future mein).
