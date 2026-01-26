# Super AI

A Flutter-based AI assistant app powered by Cloudflare Workers AI.

## Features

- 💬 **AI Chat** - Conversational AI using Llama 3.2
- 🎨 **Image Generation** - Create images with FLUX.1 Schnell
- 🗣️ **Text-to-Speech** - Convert text to spoken audio
- 🎤 **Speech-to-Text** - Transcribe voice to text
- 🔐 **Google Sign-In** - Secure authentication with Firebase
- 📜 **Chat History** - Persistent conversation storage

## Setup

### 1. Prerequisites
- Flutter SDK 3.8.1+
- Cloudflare account with Workers AI access
- Firebase project configured

### 2. Configuration

Copy the example config and add your credentials:

```bash
cp config-example.json config.json
```

Then edit `config.json` with your actual values:

```json
{
  "CLOUDFLARE_ACCOUNT_ID": "your_account_id",
  "CLOUDFLARE_API_TOKEN": "your_api_token"
}
```

### 3. Run the App

```bash
flutter pub get
flutter run --dart-define-from-file=config.json
```

## Project Structure

```
lib/
├── config.dart          # Environment configuration
├── main.dart            # App entry point
├── theme.dart           # App theming
├── screens/             # UI screens
├── services/            # API services
├── controllers/         # GetX controllers
├── models/              # Data models
└── widgets/             # Reusable widgets
```

## Tech Stack

- **Flutter** - UI framework
- **GetX** - State management & routing
- **Firebase** - Auth & Firestore
- **Cloudflare Workers AI** - LLM & image generation
