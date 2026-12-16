# WardrobeIQ

\<p align="center">   \<img src="assets/icon/app_icon.png" width="120" alt="WardrobeIQ app icon"> \</p>

\<p align="center">   \<strong>Dress with Intelligence\</strong>   \<br>   An AI-powered personal styling mobile application. \</p>

\<p align="center">   \<img src="[https://github.com/Sandali-82/WardrobeIQ-App/actions/workflows/ci.yml/badge.svg](https://github.com/Sandali-82/WardrobeIQ-App/actions/workflows/ci.yml/badge.svg)" alt="CI"> \</p>

## Overview

WardrobeIQ is the Flutter client for the WardrobeIQ platform. It lets users build a digital wardrobe, get their face shape, body shape, and skin undertone analyzed, and receive AI-generated, occasion-based outfit suggestions and personalized styling guidance.

## Try It

The app connects to a hosted backend, so you can run it without setting up your own server. Log in using the demo account, which is already confirmed and populated with sample data:

|          |                             |
| -------- | --------------------------- |
| Email    | `wardrobeiq.demo@gmail.com` |
| Password | `Wardrobeiq.demo@2026`      |

**Please do not change the demo account's password.**

> The backend runs on a free hosting tier. After a period of inactivity, the server goes to sleep, so the first request (for example, the first login) can take up to a minute. Later requests are fast.
>
> Confirmation and password reset emails open a page on the free `onrender.com` domain, which some browsers may flag with a safety warning. This does not affect the app itself, and the demo account does not require email confirmation.

## Features

- 🔐 Secure login/signup (JWT-based, connected to the WardrobeIQ API) with email confirmation and deep-link auto-login.
- 🔑 Forgot password flow: a reset link is sent by email and opens the app on the reset screen.
- 👁️ Show/hide toggle on every password field.
- 👕 Add and delete wardrobe items (with photo upload), build outfits, and log what you wear on an outfit calendar.
- 🔔 Optional outfit reminders for planned calendar entries, with customizable reminder times in Settings.
- 📐 Face shape and body shape analysis based on user measurements.
- 🎨 Skin undertone detection from a photo using Gemini Vision (via backend).
- 🧠 Occasion-based AI outfit suggestions tailored to the user's wardrobe and profile.
- 💡 Personalized styling guide covering necklines, hairstyles, sleeves, silhouettes, colors, and items to avoid.

## Tech Stack

- **Framework:** Flutter
- **Backend:** [WardrobeIQ API](https://github.com/Sandali-82/WardrobeIQ-API) (ASP.NET Core + MongoDB + Gemini API)
- **Image Hosting:** Cloudinary (direct unsigned upload from the device)
- **CI:** GitHub Actions (`flutter analyze` and `flutter test` on every push and pull request)
- **Main Packages:** `http`, `shared_preferences`, `table_calendar`, `image_picker`, `flutter_local_notifications`, `timezone`, `app_links`

## Getting Started

### Prerequisites

- Flutter SDK (Dart SDK ^3.13.3)
- An Android device or emulator

### Setup

1. Clone the repository:

```bash
git clone https://github.com/Sandali-82/WardrobeIQ-App.git
cd WardrobeIQ-App
```

2. Install dependencies:

```bash
flutter pub get
```

3. Configure the backend URL if needed.

The `baseUrl` constant is defined in `lib/services/http_api_service.dart`:

```dart
static const String baseUrl = 'https://<your-backend-ip-or-domain>:<port>';
```

The repository is already configured to use the hosted API at `https://wardrobeiq-api.onrender.com`, so you can skip this step.

To use your own [WardrobeIQ API](https://github.com/Sandali-82/WardrobeIQ-API) during local development, use your machine's local network IP (not `localhost`), so the app can reach it from a physical device or emulator on the same network.

4. Run the application:

```bash
flutter run
```

### Release Build Notes (Android)

A release build behaves differently from a debug build, so a few things are configured explicitly:

- `INTERNET` and `POST_NOTIFICATIONS` permissions are declared in the main `AndroidManifest.xml`.
- Scheduled notification receivers are declared in the manifest, so reminders are delivered after the app is closed.
- R8 shrinking is enabled for release, and `android/app/proguard-rules.pro` keeps the classes required by `flutter_local_notifications`. Without these rules, scheduling a reminder crashes in release builds.

To run a release build:

```bash
flutter run --release
```

## Deep Links

The app registers the `wardrobeiq://` scheme. The backend emails an HTTPS link that opens a small page, which then redirects to the app.

| Deep Link                                           | Action                                                         |
| --------------------------------------------------- | -------------------------------------------------------------- |
| `wardrobeiq://login-success?token=…&name=…&email=…` | After email confirmation, stores the session and opens Home.   |
| `wardrobeiq://reset-password?email=…&token=…`       | Opens the reset password screen from the password reset email. |

## Testing

Run the complete test suite:

```bash
flutter test
```

The project has **255 automated unit and widget tests**, and all of them pass. They run without a device, emulator, or network connection.

To generate test coverage:

```bash
flutter test --coverage
```

This generates `coverage/lcov.info`, which an editor extension such as Coverage Gutters can display line by line.

### How the Code Is Structured for Testing

- Screens never call the API directly. They communicate through repositories (`ClothingRepository`, `OutfitRepository`, `WornLogRepository`, `SuggestionRepository`, `ProfileRepository`, `AuthRepository`). Each repository has a static `instance`, allowing tests to replace it with a mock.

```dart
ClothingRepository.instance = MockClothingRepository();
```

- Repositories delegate to the abstract `ApiService`, implemented by `HttpApiService`. The HTTP client is injected, allowing real request and error-handling logic to be tested with a fake client.
- Platform-dependent code sits behind thin wrappers (`PhotoPicker`, `ImageUploader`, `ReminderService`), allowing screens that use the camera, uploads, or notifications to be tested.
- **Testing tools:** `flutter_test`, `mocktail`, and `MockClient` from the `http` package.

### What Is Covered

- **Widget tests for every screen:** Loading, empty, error, and success states, form validation, confirmation dialogs, navigation, and home tabs. This includes forgot password, reset password, and the reusable password field with its show/hide toggle.
- **Model tests:** `fromJson` parsing, including defaults for missing fields and UTC-to-local date conversion.
- **Service tests:**
  - `HttpApiService`: Session storage, request bodies and headers for every endpoint, backend error messages, timeouts, and connection errors.
  - `CloudinaryService`: Multipart upload requests and error handling.
  - `NotificationService`: Reminder ID logic, scheduling rules (reminders turned off, past dates, custom times, saved Settings preferences), and cancellation.
  - `DeepLinkService`: Password reset link parsing, including missing, empty, and unrelated parameters.

### Manually Tested on a Physical Android Device (Release Build)

The following features depend on actual device functionality and are not covered by automated tests:

- Camera and gallery picker, including real Cloudinary uploads.
- Reminder notifications firing at the selected time.
- Email confirmation links opening the app and logging the user in.
- Password reset links opening the reset screen and rejecting previously used links.
- Undertone analysis, outfit suggestions, and styling guide using the hosted backend.

## Screenshots

### Authentication

| Login Screen | Register Screen | Forgot Password |
|:---:|:---:|:---:|
| <img src="docs/screenshots/Login_screen.jpeg" width="180"> | <img src="docs/screenshots/Register_screen.jpeg" width="180"> | <img src="docs/screenshots/Forgot_password.jpeg" width="180"> |

### AI-Powered Style Analysis

| Face Shape Analysis | Body Shape Analysis |
|:---:|:---:|
| <img src="docs/screenshots/Face_shape_calculator.jpeg" width="180"> | <img src="docs/screenshots/Body_shape_calculator.jpeg" width="180"> |

| Skin Undertone Analysis | My Style Profile |
|:---:|:---:|
| <img src="docs/screenshots/Skin_undertone_analyzer.jpeg" width="180"> | <img src="docs/screenshots/My_style_profile.jpeg" width="180"> |

| Personalized Style Guide | AI Outfit Suggestions |
|:---:|:---:|
| <img src="docs/screenshots/AI_powered_style_guide.jpeg" width="180"> | <img src="docs/screenshots/AI_outfit_suggestion.jpeg" width="180"> |


### Digital Wardrobe & Outfit Management

| My Wardrobe | My Outfits |
|:---:|:---:|
| <img src="docs/screenshots/My_wardrobe_screen.jpeg" width="180"> | <img src="docs/screenshots/My_outfits.jpeg" width="180"> |

| Selected Outfit | Outfit Calendar |
|:---:|:---:|
| <img src="docs/screenshots/My_outfit_selected.jpeg" width="180"> | <img src="docs/screenshots/Outfit_calendar.jpeg" width="180"> |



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
