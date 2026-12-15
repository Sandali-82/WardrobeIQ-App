# WardrobeIQ


<p align="center">
  <img src="assets/icon/app_icon.png" width="120" alt="Readora app icon">
</p>


![CI](https://github.com/Sandali-82/WardrobeIQ-App/actions/workflows/ci.yml/badge.svg)

**Dress with Intelligence** — an AI-powered personal styling mobile app.

## Overview

WardrobeIQ is the Flutter client for the WardrobeIQ platform. It lets users build a digital wardrobe, get their face shape, body shape, and skin undertone analyzed, and receive AI-generated, occasion-based outfit suggestions and styling guidance.

## Try It

The app talks to a hosted backend, so you can run it without setting anything else up. Log in with the demo account, which is already confirmed and filled with sample data:

| | |
|---|---|
| Email | `wardrobeiq.demo@gmail.com` |
| Password | `Wardrobeiq.demo@2026` |

Please do not change the demo account's password.

> The backend runs on a free hosting tier. After a period of inactivity the server goes to sleep, so the first request (for example the first login) can take up to a minute. Later requests are fast.
>
> Confirmation and password reset emails open a page on the free `onrender.com` domain, which some browsers may flag with a safety warning. This does not affect the app itself, and the demo account needs no email at all.

## Features

- 🔐 Secure login/signup (JWT-based, connected to the WardrobeIQ API) with email confirmation and deep-link auto-login
- 🔑 "Forgot password" flow: a reset link is sent by email and opens the app on the reset screen
- 👁️ Show/hide toggle on every password field
- 👕 Add and delete wardrobe items (with photo upload), build outfits, and log what you wear on an outfit calendar
- 🔔 Optional "wear this today" reminders for outfits planned on the calendar, with a reminder time you can choose in Settings
- 📐 Face shape & body shape results based on user measurements
- 🎨 Skin undertone detection from a photo (Gemini vision, via backend)
- 🧠 Occasion-based AI outfit suggestions tailored to the user's wardrobe and profile
- 💡 Personalized styling guide (necklines, hairstyles, sleeves, silhouettes, colors, items to avoid)

## Tech Stack

- **Framework:** Flutter
- **Backend:** [WardrobeIQ API](https://github.com/Sandali-82/WardrobeIQ-API) (ASP.NET Core + MongoDB + Gemini API)
- **Image hosting:** Cloudinary (direct unsigned upload from the device)
- **CI:** GitHub Actions (`flutter analyze` and `flutter test` on every push and pull request)
- **Main packages:** `http`, `shared_preferences`, `table_calendar`, `image_picker`, `flutter_local_notifications`, `timezone`, `app_links`

## Getting Started

### Prerequisites

- Flutter SDK (Dart SDK ^3.13.3)
- An Android device or emulator

### Setup

1. Clone the repository

```bash
git clone https://github.com/Sandali-82/WardrobeIQ-App.git
cd WardrobeIQ-App
```

2. Install dependencies:

```bash
flutter pub get
```

3. Point the app to a backend — the `baseUrl` constant in `lib/services/http_api_service.dart`:

```dart
static const String baseUrl = 'https://<your-backend-ip-or-domain>:<port>';
```

The repository is configured to use the hosted API at `https://wardrobeiq-api.onrender.com`, so you can skip this step. To use your own [WardrobeIQ API](https://github.com/Sandali-82/WardrobeIQ-API) during local development, use your machine's local network IP (not `localhost`), so the app can reach it from a physical device or emulator on the same network.

4. Run the app:

```bash
flutter run
```

### Release build notes (Android)

A release build behaves differently from a debug build, so a few things are set up explicitly:

- `INTERNET` and `POST_NOTIFICATIONS` permissions are declared in the main `AndroidManifest.xml` (debug builds get network access automatically, release builds do not).
- The scheduled notification receivers are declared in the manifest, so reminders are delivered after the app is closed.
- R8 shrinking is on for release, and `android/app/proguard-rules.pro` keeps the classes `flutter_local_notifications` needs. Without these rules, scheduling a reminder crashes in release builds.

```bash
flutter run --release
```

## Deep Links

The app registers the `wardrobeiq://` scheme. The backend emails an `https` link that opens a small page, and that page hands over to the app:

| Link | What happens |
|---|---|
| `wardrobeiq://login-success?token=…&name=…&email=…` | After email confirmation: stores the session and opens Home |
| `wardrobeiq://reset-password?email=…&token=…` | From the password reset email: opens the reset password screen |

## Testing

Run the whole suite with:

```bash
flutter test
```

The project has **255 automated unit and widget tests**, and all of them pass. They run without a device, an emulator, or a network connection.

To see which lines the tests execute:

```bash
flutter test --coverage
```

This writes `coverage/lcov.info`, which an editor extension such as Coverage Gutters can display line by line.

### How the code is structured for testing

- Screens never call the API directly. They go through small repositories (`ClothingRepository`, `OutfitRepository`, `WornLogRepository`, `SuggestionRepository`, `ProfileRepository`, `AuthRepository`). Each one has a static `instance`, so a test can swap in a mock:

```dart
ClothingRepository.instance = MockClothingRepository();
```

- Repositories delegate to the abstract `ApiService`, which is implemented by `HttpApiService`. The HTTP client is injected, so the real request and error-handling logic can be tested with a fake client.
- Code that depends on platform plugins sits behind thin wrappers (`PhotoPicker`, `ImageUploader`, `ReminderService`), so screens that use the camera, uploads, or notifications can still be tested.
- Tooling: `flutter_test`, `mocktail`, and `MockClient` from the `http` package.

### What is covered

- **Widget tests for every screen:** loading, empty, error, and success states, form validation, confirmation dialogs, navigation, and the home tabs. This includes the forgot password and reset password screens, and the reusable password field with its show/hide toggle.
- **Model tests:** `fromJson` parsing, including defaults for missing fields and UTC to local date conversion.
- **Service tests:**
  - `HttpApiService`: session storage, request bodies and headers for every endpoint, backend error messages, timeouts, and connection errors.
  - `CloudinaryService`: multipart upload request and error handling.
  - `NotificationService`: reminder id logic, scheduling rules (reminders turned off, dates in the past, custom time, the time saved in Settings), and cancelling.
  - `DeepLinkService`: parsing of the password reset link, including missing, empty, and unrelated parameters.

### Checked manually on a physical Android device (release build)

These depend on the platform, so they are not covered by automated tests:

- Camera and gallery picker, and the real Cloudinary upload
- Reminder notifications actually firing at the chosen time
- The email confirmation link opening the app and logging the user in
- The password reset link opening the reset screen, and a used link being rejected
- Undertone analysis, outfit suggestions, and the styling guide against the hosted backend

## Screenshots

*(Coming soon — screenshots will be added once core screens are finalized.)*

## Related Repositories

- ⚙️ **Backend API (.NET):** [WardrobeIQ-API](https://github.com/Sandali-82/WardrobeIQ-API)

## License

MIT License

Copyright (c) 2026 Sandali Kodippili

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.