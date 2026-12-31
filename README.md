# MediCare - Medicine Reminder App

Flutter app (Provider, GetIt, clean architecture) with a Dart REST API.

## Run
1. flutter pub get
2. dart run server/server.dart
3. flutter run -d chrome

Android phone over USB: adb reverse tcp:8080 tcp:8080, then
flutter run --dart-define=API_URL=http://localhost:8080
