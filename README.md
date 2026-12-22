# WardrobeIQ

<p align="center">
  <img src="assets/icon/app_icon.png" width="120" alt="WardrobeIQ app icon">
</p>

<p align="center">
  <strong>Dress with Intelligence</strong>
  <br>
  An AI-powered personal styling mobile application.
</p>

<p align="center">
  <img src="https://github.com/Sandali-82/WardrobeIQ-App/actions/workflows/ci.yml/badge.svg" alt="CI">
</p>

---

## Overview

WardrobeIQ is a Flutter-based mobile application that helps users organize their clothing, manage outfits, and receive personalized styling recommendations.

The application connects to the WardrobeIQ backend API to provide profile analysis, AI-powered styling guidance, and occasion-based outfit suggestions.

Users can build a digital wardrobe, plan outfits using a calendar, track what they wear, and receive optional reminders for planned outfits.

## Try It

You can explore WardrobeIQ using the hosted backend without setting up your own server.

The following demo account is already confirmed and populated with sample data.

| | |
|---|---|
| **Email** | `wardrobeiq.demo@gmail.com` |
| **Password** | `Wardrobeiq.demo@2026` |

**Please do not change the demo account's password.**

> **Note:** The backend runs on a free hosting tier. After a period of inactivity, the server may go to sleep. The first request, such as login, can take up to a minute while the server wakes up.

> Confirmation and password reset emails open pages on the free `onrender.com` domain. Some browsers may display a safety warning for this domain. The demo account does not require email confirmation.

## Features

### Authentication and Account Management
- User registration and login.
- Email confirmation with deep-link handling and automatic login.
- Forgot-password and password-reset flows.
- Password visibility toggle on password fields.
- Session token handling.

### Digital Wardrobe
- Add and delete clothing items.
- Upload clothing photos.
- Organize clothing items for outfit creation.
- Manage wardrobe items through the mobile interface.

### Outfit Management
- Build outfits using wardrobe items.
- Manage saved outfits.
- Plan outfits using the calendar.
- Record worn outfits and track outfit history.

### Calendar and Reminders
- View planned outfits and worn logs using a calendar.
- Schedule optional reminders for planned outfits.
- Customize reminder times through Settings.

### Personal Style Analysis
- Face shape classification.
- Body shape classification using measurements.
- Skin undertone analysis using Gemini Vision through the backend API.

### AI-Powered Styling
- Occasion-based outfit suggestions.
- Personalized styling guidance.
- Recommendations based on profile information.

## Technology Stack

| Area | Technologies |
|---|---|
| Mobile application | Flutter, Dart |
| Backend API | ASP.NET Core |
| Database | MongoDB |
| AI integration | Gemini API |
| Image storage | Cloudinary |
| API communication | HTTP |
| State and local preferences | Shared Preferences |
| Calendar | Table Calendar |
| Image selection | Image Picker |
| Deep links | App Links |
| Local notifications | Flutter Local Notifications, Timezone |
| CI/CD | GitHub Actions |
| Testing | Flutter Test, Mocktail, HTTP Mock Client |

## Secure Image Uploads

WardrobeIQ uses a backend-authorized Cloudinary upload flow.

1. The Flutter application requests an upload signature from the WardrobeIQ API.
2. The backend generates the upload authorization.
3. The application uploads the image directly to Cloudinary using the generated signature.
4. The application validates the upload response, including the authorized public ID and secure image URL.

Additional client-side checks include:

- Image file existence and non-empty content.
- A 10 MB client-side file size limit.
- Supported image formats: JPG, JPEG, PNG, and WebP.
- HTTPS validation for the upload and delivery URLs.

The Cloudinary API secret is not stored in the Flutter application.

## Getting Started

### Prerequisites

- Flutter SDK (stable channel).
- Dart SDK `^3.13.3`.
- Android Studio or another compatible Flutter development environment.
- Android emulator or physical Android device.
- Git.

### 1. Clone the Repository

```bash
git clone https://github.com/Sandali-82/WardrobeIQ-App.git
cd WardrobeIQ-App
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure the Backend URL

The application communicates with the WardrobeIQ backend through the API service.

The API base URL is configured in:

```text
lib/services/http_api_service.dart
```

The repository is already configured to use the hosted WardrobeIQ API:

```text
https://wardrobeiq-api.onrender.com
```

If you want to use a locally running backend, update the base URL to the appropriate address.

For an Android emulator, use the emulator-accessible host address rather than `localhost`. For a physical device, use your computer's local network IP address and ensure both devices can communicate.

### 4. Run the Application

```bash
flutter run
```

## Deep Links

WardrobeIQ uses application deep links to handle email confirmation and password reset flows.

### Email Confirmation

```text
wardrobeiq://login-success?token=...&name=...&email=...
```

After successful confirmation, the application handles the deep link and completes the login flow.

### Password Reset

```text
wardrobeiq://reset-password?email=...&token=...
```

The application opens the password reset screen using the information provided by the link.

## Android Release Notes

The Android application includes configuration for:

- Internet access.
- Notification permissions.
- Scheduled local notifications.
- Notification receivers.
- Release-build optimizations and required ProGuard keep rules for notification functionality.

To run a release build:

```bash
flutter run --release
```

To generate an Android APK:

```bash
flutter build apk --release
```

## Project Structure

```text
lib/
├── app_theme.dart
├── main.dart
├── models/
│   ├── clothing_item.dart
│   ├── cloudinary_upload_signature.dart
│   ├── outfit.dart
│   └── worn_log.dart
├── repositories/
│   ├── auth_repository.dart
│   ├── clothing_repository.dart
│   ├── outfit_repository.dart
│   ├── profile_repository.dart
│   ├── suggestion_repository.dart
│   └── worn_log_repository.dart
├── screens/
│   ├── body_shape_screen.dart
│   ├── calendar_screen.dart
│   ├── face_shape_screen.dart
│   ├── forgot_password_screen.dart
│   ├── home_screen.dart
│   ├── login_screen.dart
│   ├── outfits_screen.dart
│   ├── outfit_builder_screen.dart
│   ├── outfit_picker_sheet.dart
│   ├── profile_edit_screen.dart
│   ├── profile_screen.dart
│   ├── register_screen.dart
│   ├── reset_password_screen.dart
│   ├── startup_router.dart
│   ├── styling_guide_screen.dart
│   ├── suggestion_screen.dart
│   ├── undertone_screen.dart
│   └── wardrobe_screen.dart
├── services/
│   ├── api_service.dart
│   ├── cloudinary_service.dart
│   ├── deep_link_service.dart
│   ├── http_api_service.dart
│   ├── image_uploader.dart
│   ├── notification_service.dart
│   ├── photo_picker.dart
│   ├── reminder_service.dart
│   └── token_storage.dart
└── widgets/
    └── password_field.dart

test/
├── helpers/
├── models/
├── screens/
├── services/
├── widgets/
└── widget_test.dart
```

## Testing

The application includes automated unit and widget tests.

### Test Results

| Metric | Result |
|---|---:|
| Automated tests passed | 270 |
| Line coverage | 88.6% |

All 270 tests passed in the local test run.

### Run Tests

Run the complete test suite:

```bash
flutter test
```

Generate a coverage report:

```bash
flutter test --coverage
```

The coverage output is generated at:

```text
coverage/lcov.info
```

### Testing Approach

The application uses a repository-based architecture to separate UI components from API communication.

- Screens interact with repositories instead of directly calling HTTP endpoints.
- Repositories delegate API operations through the abstract `ApiService`.
- `HttpApiService` handles actual HTTP communication.
- HTTP clients can be injected to support isolated testing.
- Replaceable repository instances allow tests to use mock implementations.
- Platform-dependent functionality is separated through services and wrappers.

### Test Coverage Areas

The automated test suite includes:

- Widget tests for application screens.
- Model parsing, defaults, and data conversion.
- HTTP API service behavior.
- Cloudinary upload handling.
- Deep-link handling.
- Notification scheduling and behavior.
- Password field behavior.

### Manual Device Testing

The application has also been manually tested using an Android release build, including:

- Camera and gallery image selection.
- Cloudinary image uploads.
- Local notification reminders.
- Email confirmation deep-link handling.
- Password reset deep-link handling.
- Password reset token reuse rejection.
- Skin undertone analysis.
- Occasion-based outfit suggestions.
- Styling guide functionality.

## Continuous Integration

WardrobeIQ uses GitHub Actions to automatically analyze and test the Flutter application.

**Workflow:** `.github/workflows/ci.yml`

The workflow runs on:

- Pushes to `main`.
- Pull requests targeting `main`.

### CI Pipeline

| Step | Description |
|---|---|
| Checkout | Retrieves the repository |
| Flutter setup | Installs Flutter `3.47.4` stable |
| Dependencies | Runs `flutter pub get` |
| Static analysis | Runs `flutter analyze --no-fatal-infos` |
| Automated tests | Runs `flutter test --coverage` |
| Coverage report | Generates an HTML report using LCOV |
| Artifact upload | Uploads the HTML coverage report |

The generated coverage report is available as a GitHub Actions artifact named:

```text
coverage-report
```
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


## Related Repository

**Backend API:** [WardrobeIQ-API](https://github.com/Sandali-82/WardrobeIQ-API)

## License

This project is licensed under the MIT License.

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