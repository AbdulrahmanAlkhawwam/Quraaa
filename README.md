<p align="center">
  <img src="assets/images/branding/quraaa_icon.svg" width="112" alt="Katateeb icon: three stacked books">
</p>

<h1 align="center">Katateeb · كتاتيب</h1>

<p align="center">
  A bilingual (Arabic / English) book app built with Flutter: find books, authors and libraries,<br>
  preview real pages, buy and read, and sell your own copies.
</p>

<p align="center">
  <a href="https://github.com/AbdulrahmanAlkhawwam/katateeb/releases/latest"><img src="https://img.shields.io/badge/Download-Android%20APK-0F9D58?style=for-the-badge&logo=android&logoColor=white" alt="Download the Android APK"></a>
</p>

<p align="center">
  <img src="docs/screenshots/home-ar.webp" width="190" alt="Home in Arabic: pick of the day, order status and authors">
  <img src="docs/screenshots/book-ar.webp" width="190" alt="Book page with a 3D cover, details and preview">
  <img src="docs/screenshots/library-ar.webp" width="190" alt="Library page with rating, authors and recent books">
  <img src="docs/screenshots/badges-ar.webp" width="190" alt="Badges screen with 3D medals">
</p>

> **Demo project.** The catalogue is sample content: public-domain books with generated covers, and fictional libraries. The app talks to its own backend API, kept in a separate repository. The project was first named *Quraaa*, so that name still appears in the package id and the deep links.

## Screenshots

**Arabic, light**

<p align="center">
  <img src="docs/screenshots/shelves-ar.webp" width="190" alt="Recommended and most popular books on shelves">
  <img src="docs/screenshots/authors-ar.webp" width="190" alt="Authors tab">
  <img src="docs/screenshots/preview-ar.webp" width="190" alt="Full-screen page preview">
</p>

**English, dark**

<p align="center">
  <img src="docs/screenshots/home-en-dark.webp" width="190" alt="Home in English, dark mode">
  <img src="docs/screenshots/book-en-dark.webp" width="190" alt="Book page in English, dark mode">
  <img src="docs/screenshots/search-en-dark.webp" width="190" alt="Search results in dark mode">
</p>

## Features

**Account and onboarding**
- Phone-number registration and login with OTP verification
- Forgot / reset / change password, with automatic token refresh and session-expiry handling
- Onboarding steps for age, gender and reading interests
- Notification and location permission screens
- Account type (membership) screen with Free, Plus and Premium plans

**Discovery**
- Home feed with a pick of the day, authors, and shelves of recommended and most-popular books
- Arabic books for the Arabic interface, English books for the English one
- Page preview with swipe, zoom and thumbnails
- Book catalogue, search by book, author or library, and library, book and author pages
- Favourites list

**Shopping and orders**
- Cart and checkout, with payment completed in a hosted checkout page that returns to the app
- Order history, order details, cancellation and shipping location
- Saved delivery locations picked on a map (OpenStreetMap via `flutter_map`, current position via `geolocator`)
- Purchased books, downloaded and cached on the device with AES-GCM encryption (key kept in secure storage)

**Selling**
- Sell a book: ISBN lookup, photos from camera or gallery, and a "My listings" screen
- Seller order handling (processing / fulfilled)
- Library registration flow for bookstores

**Reading**
- PDF reader rendered through a native platform channel, with a text layer and saved text notes
- Screenshot blocking while a book is open (on supported platforms)
- Local file explorer to open documents stored on the device, with an "opened files" history

**Community**
- Badges for reading activity (sample data for now)
- Ratings and reviews (add, edit, delete) and reporting a book

**App settings**
- Arabic / English, light / dark appearance, notification preferences, profile and personal data editing
- Push notifications through Firebase Cloud Messaging

## Architecture

Feature-first Clean Architecture: each feature in `lib/features/` has `data`, `domain` and `presentation` layers, with BLoC/Cubit as the view model and use cases between the UI and repositories. Shared infrastructure lives in `lib/core/`.

```
lib/
├── main.dart                 # bootstrap, zone + global error handlers
├── app.dart                  # MaterialApp.router, theme, locale
├── core/
│   ├── architecture/         # Result<T>, UseCase, BaseRepository, SyncableEntity
│   ├── config/               # AppConfig (values from --dart-define)
│   ├── connectivity/         # ConnectivityService, OfflineRouteGuard
│   ├── database/             # DatabaseService contract
│   ├── di/                   # get_it service locator
│   ├── error_monitoring/     # AppLogger, Crashlytics, Telegram reports, BLoC observer
│   ├── errors/               # exceptions, failures, error mapper, message resolver
│   ├── localization/         # easy_localization setup, supported locales
│   ├── network/              # Dio client and interceptors
│   ├── routing/              # go_router configuration and redirects
│   ├── services/             # Firebase, notifications, storage, permissions
│   ├── sync/                 # sync queue, worker, manager, conflict resolver
│   ├── theme/                # colours, spacing, typography, theme cubit
│   └── widgets/              # shared UI components
└── features/
    ├── auth/  books/  cart/  orders/  purchases/  pdf_reader/
    ├── book_assistant/  book_engagement/  sell_book/  libraries/
    └── ...                   # 20 features in total
```

Key pieces of the core:

- **Typed results.** Repositories return a sealed `Result<T>` (`Success` / `ResultFailure`), and newer code uses `fpdart`'s `Either`. Exceptions are mapped to `Failure` types in one place (`ErrorMapper`) and turned into localised messages.
- **Offline-first foundations.** `BaseRepository<T>` defines `getCached()` and `sync()`, entities can implement `SyncableEntity` (`id`, `updatedAt`, `isDirty`), and `core/sync/` defines a pending-operation queue, a sync worker, a sync manager and a pluggable `ConflictResolver`. These are currently contracts: the local database and sync worker do not have concrete implementations yet. Purchased books already have a working encrypted local cache.
- **Connectivity handling.** `ConnectivityService` checks real internet access (not just network state). A Dio `ConnectivityInterceptor` rejects requests immediately when offline, and `OfflineRouteGuard` moves the user out of screens that need a connection (such as registration and OTP).
- **Networking.** A single Dio client with interceptors for auth (attach token, refresh once, retry), the current language, connectivity, and request logging. A `SessionExpiryController` tells the router when the session is no longer valid.
- **Error monitoring.** `runZonedGuarded`, `FlutterError.onError`, `PlatformDispatcher.onError` and an isolate error listener all report to `AppLogger`. Reports carry device info, user context, current route and navigation history, BLoC events and failing API calls, with passwords, tokens and similar values redacted. They go to Firebase Crashlytics and, if configured, to a Telegram chat. Duplicate reports are throttled, and reports made while offline are cached and sent later.
- **Routing and DI.** `go_router` with auth-aware redirects; dependencies are registered in `get_it`.

More detail: [`docs/architecture/architecture.md`](docs/architecture/architecture.md) and [`docs/DECISIONS.md`](docs/DECISIONS.md).

## Tech stack

| Area | Packages |
|---|---|
| Framework | Flutter, Dart SDK `^3.12.0` |
| State management | `flutter_bloc` ^9.1.0, `equatable` ^2.0.7 |
| Functional types | `fpdart` ^1.2.0 |
| Navigation | `go_router` ^16.0.0, `animations` ^2.0.11 |
| Dependency injection | `get_it` ^8.0.3 |
| Networking | `dio` ^5.9.2, `http` ^1.6.0 |
| Connectivity | `connectivity_plus` ^7.1.1, `internet_connection_checker_plus` ^3.1.0 |
| Firebase | `firebase_core` ^4.10.0, `firebase_messaging` ^16.3.0, `firebase_crashlytics` ^5.2.4 |
| Notifications | `flutter_local_notifications` ^17.1.2, `permission_handler` ^11.3.0 |
| Storage and security | `shared_preferences` ^2.5.5, `flutter_secure_storage` ^10.3.1, `cryptography` ^2.9.0, `path_provider` ^2.1.6 |
| Localization | `easy_localization` ^3.0.8, `flutter_localizations` |
| Maps and location | `flutter_map` 8.3.1, `latlong2` 0.9.1, `geolocator` ^13.0.0 |
| Checkout | `flutter_web_auth_2` ^5.1.0, `url_launcher` ^6.3.2 |
| UI | `hugeicons`, `flutter_svg`, `cached_network_image`, `shimmer`, `pinput`, `smooth_page_indicator`, `infinite_scroll_pagination`, `intl_phone_number_input` |
| Device | `image_picker`, `package_info_plus`, `flutter_device_info_plus` |
| Testing | `flutter_test`, `mocktail` ^1.0.4, `flutter_lints` ^6.0.0 |

Fonts: Thmanyah Sans and Thmanyah Serif Display (bundled in `assets/fonts/`).

## Getting started

### Requirements

- Flutter SDK with Dart `^3.12.0` (CI uses Flutter 3.44.2, stable channel)
- A Firebase project (Cloud Messaging and Crashlytics)
- Nothing else: the app uses the deployed demo API unless you point it at your own

### 1. Install dependencies

```bash
flutter pub get
```

There is no code generation step (`build_runner` is not used).

### 2. Configure Firebase

The repository contains `lib/firebase_options.dart` and `firebase.json`. To point the app at your own Firebase project:

```bash
flutterfire configure
```

This writes `android/app/google-services.json` (not committed) and regenerates `lib/firebase_options.dart`. For iOS/macOS, add `GoogleService-Info.plist` the same way.

### 3. Configuration values

All configuration is read at compile time with `--dart-define`. Nothing is loaded from a bundled `.env` file. Copy `.env.example` to `.env` as a local reference (it is git-ignored) and pass the values as defines.

| Name | Required | Purpose |
|---|---|---|
| `HOST` | No | Backend host (defaults to the deployed demo API); `https://` is added if no scheme is given |
| `BASEURL` | No | API path segment after the host (default `api`) |
| `APP_ENV` | No | `development` or `production` (defaults from build mode) |
| `LATEST_VERSION` | No | Latest published app version |
| `TELEGRAM_BOT_TOKEN` | No | Bot used for error reports; reporting is disabled when empty |
| `TELEGRAM_CHAT_ID` | No | Chat that receives error reports |

### 4. Run

```bash
flutter run
```

To use your own backend:

```bash
flutter run --dart-define=HOST=<your-api-host> --dart-define=BASEURL=<api-path>
```

### Tests and analysis

```bash
flutter analyze
flutter test
```

### Release builds

`scripts/build_android_release.sh` (and `.ps1`) builds an Android release with the defines above, and `scripts/release_android.sh` uploads it to Firebase App Distribution. The GitHub Actions workflow `.github/workflows/firebase_app_distribution.yml` does the same in CI using repository secrets (`HOST`, `BASEURL`, `GOOGLE_SERVICES_JSON`, `FIREBASE_SERVICE_ACCOUNT`, `FIREBASE_ANDROID_APP_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_TESTER_GROUPS`). See [`docs/firebase_app_distribution.md`](docs/firebase_app_distribution.md).

## Localization

- Languages: Arabic (`ar`) and English (`en`), via `easy_localization`.
- Strings live in `assets/translations/ar.json` and `assets/translations/en.json`, grouped by feature.
- The chosen language is saved on the device and restored at startup; it is also sent to the backend on every request by the language interceptor.
- Arabic switches the whole UI to right-to-left through Flutter's locale handling.

To add a string, add the same key to both JSON files and use `'feature.key'.tr()` in the widget.

## Team

| | |
|---|---|
| **Abdulrahman Alkhawwam** | [@AbdulrahmanAlkhawwam](https://github.com/AbdulrahmanAlkhawwam) |
| **Ali Asaad** | [@AliAsaad715](https://github.com/AliAsaad715) |
| **Noureddine Al Sati** | [@NourDeenSati](https://github.com/NourDeenSati) |
| **Hadi Al-Mirie** | [@Hadi-Al-Mirie](https://github.com/Hadi-Al-Mirie) |

## Security

See [`SECURITY.md`](SECURITY.md) for how to report a vulnerability.
