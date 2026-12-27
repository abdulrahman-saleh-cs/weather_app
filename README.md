# Daycast

Daycast is a weather app I built with Flutter. It works in English and Arabic.

[Download for Android and Windows](https://github.com/abdulrahman-saleh-cs/weather_app/releases/latest)

## Screenshots

<img src="docs/screenshots/home.png" width="200"> <img src="docs/screenshots/arabic.png" width="200"> <img src="docs/screenshots/rain.png" width="200">

<img src="docs/screenshots/cities.png" width="200"> <img src="docs/screenshots/alerts.png" width="200"> <img src="docs/screenshots/settings.png" width="200">

## Desktop and web

On a wide screen, Daycast uses a two-column layout with a refresh button and hover effects. With a mouse you delete a city with a button instead of swiping, and Esc goes back.

**Windows**

<img src="docs/screenshots/windows.png" width="700">

<img src="docs/screenshots/windows-cities.png" width="700">

**Arabic (right-to-left)**

<img src="docs/screenshots/windows-arabic.png" width="700">

<img src="docs/screenshots/windows-arabic-cities.png" width="700">

**Web**

<img src="docs/screenshots/web.png" width="700">

To build the web version:

```bash
flutter build web --release
```

## Platforms

- **Android:** main platform, with push notifications
- **Windows:** desktop app
- **Web:** runs in the browser with `flutter run -d edge`
- **iPhone:** unsigned IPA built with GitHub Actions, no push notifications

## What it does

You can check the current, hourly and daily weather, search for cities and save them, or use your current location. If you lose your connection, the app can still show the weather it saved earlier that day.

It also warns you about things like rain, strong wind, heat or dust. I calculate these alerts from the forecast, so they are not official warnings. On Android they can arrive as push notifications.

## Built with

- Flutter, with Cubit for state management and get_it for dependency injection
- dio for requests, sqflite and shared_preferences for local storage
- Firebase for push notifications
- Open-Meteo for weather data and BigDataCloud for place names

The code is split by feature, and each feature has data, domain and presentation layers. For push alerts, a Dart script in `tool/` runs every hour on GitHub Actions, checks the forecast for saved cities and sends new alerts.

## Run it

```bash
git clone https://github.com/abdulrahman-saleh-cs/weather_app.git
cd weather_app
flutter pub get
flutter run
```

To use your own Firebase project, replace `android/app/google-services.json`, turn on Anonymous sign-in, Firestore and Cloud Messaging, and add a `FIREBASE_SERVICE_ACCOUNT` secret in GitHub.

## Build for Windows

You need Visual Studio with "Desktop development with C++".

```bash
flutter build windows --release
```

The app is in `build/windows/x64/runner/Release/`. Share the whole folder, not only `Daycast.exe`.

## Signing the Android release

Create a keystore, then add `android/key.properties` with `storeFile`, `storePassword`, `keyAlias` and `keyPassword`. Do not commit either file.

## Not done yet

- Push notifications don't work on iOS.

Weather data by [Open-Meteo](https://open-meteo.com/) (CC BY 4.0).
