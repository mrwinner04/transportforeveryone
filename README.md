# RideCard

Working prototype for the RideCard university project (Eindhoven): a clearer pickup for passengers with mobility limitations.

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
```

Requires Android 7.0+ (minSdk 24, needed by `flutter_tts`). For Read aloud, the device needs a Dutch/English text-to-speech voice installed (Settings → Text-to-speech).

## Code

- `lib/models.dart`: profile, trip, needs (practical help only, no diagnosis)
- `lib/app_state.dart`: in-memory state and the send/confirm loop
- `lib/strings.dart`: all EN/NL text
- `lib/screens/`: profile, today, driver, status
