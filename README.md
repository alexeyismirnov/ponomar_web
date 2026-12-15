# Ponomar — Orthodox Church Calendar

Flutter web app (also runs as a Telegram Mini App) with the daily Orthodox
calendar: date & old-style date, week/tone, feasts and their signs, fasting
days, icons of the saints, reading of the day, lives of saints, troparia and
kontakia, a monthly calendar, and a library (Bible, prayerbook, liturgical
books).

UI available in Russian, English and Traditional Chinese.

## Design

The UI is built on a small design system in `lib/theme/app_theme.dart`
(parchment/oxblood/antique-gold palette, Cormorant Garamond for display type,
Inter for UI text). The shell adapts to the form factor: a sidebar on wide
screens, a floating bottom navigation bar on narrow screens (phones and the
Telegram Mini App). Inside Telegram, the app follows the Telegram color
scheme; standalone, it follows the system preference or the user's override
(persisted).

Fonts in `assets/fonts/` are bundled from Google Fonts under the SIL Open
Font License (see `assets/fonts/OFL-*.txt`).

## Develop

```sh
flutter pub get
flutter run -d chrome
```

## Build

```sh
flutter build web --release
```

Output in `build/web/`. Deployed with Firebase Hosting (`firebase.json`).
