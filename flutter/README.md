# Live cricket scores in Flutter

An Android, iOS and web app showing every live cricket match with its score, run rate and last balls, from the free Fancy Odds cricket API.

1. Get a free key: https://fancyodds.live/free-cricket-api
2. Run it:

```bash
flutter pub get
flutter run --dart-define=FANCYODDS_FREE_KEY=fo_free_...
```

Pull down to refresh; it also refreshes every 15 seconds. The API code is the `FreeCricketApi` class in `lib/main.dart`; copy it into your own app. `flutter test` runs a widget test against a mocked API.

Data by Fancy Odds (https://fancyodds.live/free-cricket-api).
