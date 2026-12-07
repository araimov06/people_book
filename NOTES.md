# Lab 12 notes: People Book

## Part 1
- **Seed twice / no seed twice.** With `seed=lab12` two runs gave the same three people (Douglas, Ibralina, ایلیا). Without a seed two runs gave different people each time (Johnny, Estela, Buse, then Melike, Juni, Maya). A seed makes the response repeatable, so page 2 always belongs to page 1 and tests can rely on known data.
- **Nested JSON.** Two levels deep: `location.coordinates.latitude`. A number sent as a string: the coordinates (`"-69.8246"`). A unique id: `login.uuid`.
- **Postcode types, `nat=us,gb,nl`, 20 results.** GB: String (9), US: int (7), NL: String (4). One field, two types, which is why the model uses `toString()`.
- **`gender=female` with a seed.** The filter was not respected: the response contained both `male` and `female`.
- **No `total` in `info`.** The app cannot know when the list ends, so Load more can never know it is on the last page; it can only keep asking for the next page.

## Part 2
- `as double` on `"-69.8246"` throws a type error (a String is not a double). The right call is `double.parse(value.toString())`.
- Ignoring every key we do not need is the safe default: the model cannot break when the API adds or changes fields, and sensitive data (here `login.password` and the hashes) never enters memory, state or the database.

## Part 3
- Retry keeps the seed because the user wants the same list that failed to load. Pull to refresh changes the seed because the user explicitly asks for new people.
- Lab 11's API could return one item by id, so details needed a second request. randomuser.me cannot return one person by id, and the list response already holds every field, so details just receive the `Person`.

## Part 4
- Theme: belongs (small setting). Login token: does not (shared_preferences is plain text; a token needs secure storage). 500 favourites: does not (structured records to sort, search and count: SQLite). Last seed: belongs (one small string).
- A key misspelled in one getter gives no compiler error: the read returns null and falls back to the default, so the user sees a setting that "does not save". Constants prevent this.
- Device Explorer / `adb` result: the values live in `shared_prefs/FlutterSharedPreferences.xml`. The format is XML. Every key has a `flutter.` prefix: `flutter.page_size` (long, 50), `flutter.dark_mode` (boolean, true), `flutter.seed` (string), `flutter.nationalities` (string: a base64 list prefix, then `!`, then the JSON `["us","fr"]`).
- After uninstalling and reinstalling: **[FILL IN what you saw: dark mode, page size and favourites back to defaults / empty?]** Uninstalling deletes the app's private data (preferences and database).

## Part 5
- Interpolating `O'Brien` into the SQL string: the apostrophe ends the string early, so the query is a syntax error (and with other input it is SQL injection). With `whereArgs` the value is sent as data, so any characters are safe. The test `search with an apostrophe` shows this working.
- `no such column` after T16: `onCreate` only runs when the file does not exist, so the old file keeps the old table. Fix 1: uninstall the app (loses all user data). Fix 2: raise `version` and write `onUpgrade` with `ALTER TABLE`. Only fix 2 is acceptable for real users.
- The table stores the whole person because the API cannot return one person by id and favourites must work offline.
- `SELECT nat, COUNT(*) FROM favourites GROUP BY nat` result: **[PASTE RESULT]**
- Birthday (T16): stored as INTEGER, UTC milliseconds since epoch, because SQLite has no DateTime. Latitude and longitude: REAL. id value: nullable TEXT.

## Checkpoint questions
1. JSON `String` (response body, `people_api.dart`) -> `Map<String, dynamic>` (`jsonDecode` in `_get`) -> `Person` (`Person.fromJson` via `PeoplePage.fromJson`) -> row `Map<String, Object?>` (`Person.toMap` in `FavouritesDb.add`, stored in `favourites`). After a restart with no network: row (`FavouritesDb.all`) -> `Person` (`Person.fromMap`) -> `FavouritesState` (`FavouritesCubit.load`) -> widgets (`FavouritesScreen`).
2. Network: fresh people; not in prefs or SQLite because they change on every request and are not ours. shared_preferences: theme, page size, nationalities, seed; not on the network (the API stores nothing) and not in SQLite (single small values need no table). SQLite: the favourites; not in prefs (a list of structured records to sort, search and count) and not on the network (read-only API).
3. Together, a seed and a page number give a repeatable, paged list: the same seed with page N always returns the same N-th page, so Load more continues one list. The app saves the seed so the same people appear after a restart.
4. `onCreate` runs only when the database file does not exist yet. `onUpgrade` runs when the file exists with a lower version than the one requested. Reinstalling to fix a schema change deletes all the user's favourites and notes.
5. Every query value goes through `?` so the database treats it as data, which prevents SQL injection and broken queries such as `O'Brien`. Preference keys are constants because a typo is not a compile error: it silently reads null and writes to a key nobody reads.
