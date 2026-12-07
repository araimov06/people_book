# People Book: how to use this folder

1. `flutter create people_book --empty` and `cd people_book`
2. `flutter pub add http flutter_bloc shared_preferences sqflite path`
   `flutter pub add --dev bloc_test sqflite_common_ffi`
3. Copy `lib/`, `test/`, `bin/` and `NOTES.md` from this folder over the new project (replace main.dart).
4. Add `<uses-permission android:name="android.permission.INTERNET"/>` to android/app/src/main/AndroidManifest.xml.
5. Replace `test/fixtures/people.json` with a REAL response (see "Only you can do").
6. `flutter analyze` and `flutter test`.
