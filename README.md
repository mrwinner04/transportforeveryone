# RideCard

Working prototype for the RideCard university project (Eindhoven): a clearer pickup for passengers with mobility limitations.

## Try it on your phone

Open **https://mrwinner04.github.io/transportforeveryone/** or scan the QR code. It runs in the browser on Android and iPhone, with nothing to install.

<img src="presentation/ridecard-qr.png" alt="QR code to the RideCard web app" width="220">

## The loop

1. **Passenger → Profile**: needs saved once (mobility aid, boarding help, communication, language).
2. **Passenger → Today**: quick toggles for today's needs, then **Send to driver**.
3. **Driver** (switch at the top): reads the card, can tap **Read aloud** (NL/EN voice), taps **Got it**.
4. **Passenger → Status**: shows "Sent" and "Driver saw it" with the time.

Both roles run on one device, as described under Limitations in the presentation. Data is mock data held in memory and resets on every launch. You can also reset it from the ⋮ menu. If the passenger changes anything after sending, they are asked to send again, and the driver keeps seeing the last card that was sent.

## Run

```
flutter pub get
flutter run            # on a connected Android phone or emulator
flutter test           # loop test + 200% text size test
flutter build apk      # APK in build/app/outputs/flutter-apk/
flutter build web --release --base-href /transportforeveryone/   # web version
```

The web version is served by GitHub Pages from the `gh-pages` branch: copy `build/web` there (plus an empty `.nojekyll`) and push.

Requires Android 7.0+ (minSdk 24, needed by `flutter_tts`). For Read aloud, the device needs a Dutch/English text-to-speech voice installed (Settings → Text-to-speech).

## Code

- `lib/models.dart`: profile, trip, needs (practical help only, no diagnosis)
- `lib/app_state.dart`: in-memory state and the send/confirm loop
- `lib/strings.dart`: all EN/NL text
- `lib/screens/`: profile, today, driver, status
