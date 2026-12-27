# Daycast

Daycast is a weather app I built with Flutter. It runs on Android, iPhone, Windows and the web, in English and Arabic.

**[Download for Android and Windows](https://github.com/abdulrahman-saleh-cs/weather_app/releases/latest)**

## Features

- Current, hourly and daily weather, with city search, saved cities and your current location.
- An animated sky, rain and snow that land on the cards, and weather sounds.
- Alerts for rain, strong wind, heat or dust. I calculate them from the forecast, so they are not official warnings.
- Saved weather when you are offline.
- Full right-to-left layout in Arabic.
- A short app tour for new users.

## Screenshots

### Phone

<p>
  <img src="docs/screenshots/home.png" width="240">
  <img src="docs/screenshots/arabic.png" width="240">
  <img src="docs/screenshots/rain.png" width="240">
</p>
<p>
  <img src="docs/screenshots/cities.png" width="240">
  <img src="docs/screenshots/alerts.png" width="240">
  <img src="docs/screenshots/settings.png" width="240">
</p>

### Desktop and web

| | English | Arabic |
|---|---|---|
| **Home** | <img src="docs/screenshots/windows.png" width="400"> | <img src="docs/screenshots/windows-arabic.png" width="400"> |
| **Cities** | <img src="docs/screenshots/windows-cities.png" width="400"> | <img src="docs/screenshots/windows-arabic-cities.png" width="400"> |

<img src="docs/screenshots/web.png" width="600">

*The web version.*

## Platforms

| Platform | Notes |
|---|---|
| Android | Main platform, with push notifications |
| Windows | Desktop app with a wide layout, hover effects and Esc to go back |
| Web | Same wide layout in the browser |
| iPhone | Unsigned IPA built with GitHub Actions, no push notifications |

## Built with

- Flutter, with Cubit for state management and get_it for dependency injection
- dio for requests, sqflite and shared_preferences for local storage
- Firebase for push notifications
- Open-Meteo for weather data and BigDataCloud for place names

The code is split by feature, with data, domain and presentation layers. For push alerts, a Dart script in `tool/` runs every hour on GitHub Actions, checks the forecast for saved cities and sends new alerts.

## Run it

```bash
git clone https://github.com/abdulrahman-saleh-cs/weather_app.git
cd weather_app
flutter pub get
flutter run
```

Run the tests with `flutter test`.

To use your own Firebase project, replace `android/app/google-services.json`, turn on Anonymous sign-in, Firestore and Cloud Messaging, and add a `FIREBASE_SERVICE_ACCOUNT` secret in GitHub.

## Build it

```bash
flutter build apk --release
flutter build windows --release
flutter build web --release
```

- **Android:** to sign with your own key, add `android/key.properties` with `storeFile`, `storePassword`, `keyAlias` and `keyPassword`. Do not commit it or the keystore.
- **Windows:** you need Visual Studio with "Desktop development with C++". Share the whole `build/windows/x64/runner/Release/` folder, not only `Daycast.exe`.

## Not done yet

- Push notifications don't work on iOS.

Weather data by [Open-Meteo](https://open-meteo.com/) (CC BY 4.0).
