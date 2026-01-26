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

#### Getting Cloudflare Credentials

**Account ID:**
1. Log in to the [Cloudflare Dashboard](https://dash.cloudflare.com/)
2. Click on **Workers & Pages** in the left sidebar
3. Your **Account ID** is displayed on the right side of the overview page

**API Token:**
1. Go to [Cloudflare API Tokens](https://dash.cloudflare.com/profile/api-tokens)
2. Click **Create Token**
3. Select **Create Custom Token**
4. Configure the token:
   - **Token name:** `Workers AI Token` (or any name)
   - **Permissions:** 
     - Account → Workers AI → Read
   - **Account Resources:** Include your account
5. Click **Continue to summary** → **Create Token**
6. Copy the token immediately (it won't be shown again)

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
