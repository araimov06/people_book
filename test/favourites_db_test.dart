import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person person(String uuid, String first, [String last = 'Test']) => Person(
      uuid: uuid,
      firstName: first,
      lastName: last,
      email: '$first@example.com',
      phone: '123',
      city: 'Town',
      country: 'Land',
      postcode: '1000',
      nat: 'US',
      age: 30,
      thumbnail: 't',
      picture: 'p',
      birthday: DateTime.utc(1996, 1, 1),
      latitude: 1.5,
      longitude: -2.5,
    );

void main() {
  setUpAll(sqfliteFfiInit);

  late FavouritesDb db;
  setUp(() async {
    db = await FavouritesDb.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
  });
  tearDown(() => db.close());

  test('all() is newest first and adding the same person again keeps count at 2', () async {
    await db.add(person('a', 'Ann'), savedAt: DateTime(2026, 1, 1));
    await db.add(person('b', 'Ben'), savedAt: DateTime(2026, 1, 2));
    expect((await db.all()).map((x) => x.uuid), ['b', 'a']);
    await db.add(person('a', 'Ann'), savedAt: DateTime(2026, 1, 3));
    expect(await db.count(), 2);
  });

  test('after remove, isFavourite is false', () async {
    await db.add(person('a', 'Ann'));
    expect(await db.isFavourite('a'), true);
    await db.remove('a');
    expect(await db.isFavourite('a'), false);
  });

  test("search with an apostrophe (O'Brien) is safe because of ? arguments", () async {
    await db.add(person('a', 'Sean', "O'Brien"));
    await db.add(person('b', 'Ben'));
    final found = await db.search("O'Brien");
    expect(found.map((x) => x.uuid), ['a']);
  });

  test('note can be saved and read back', () async {
    await db.add(person('a', 'Ann'));
    await db.updateNote('a', 'met at the lab');
    expect((await db.all()).single.note, 'met at the lab');
  });

  test('a version 1 database upgrades to 2 and keeps its rows', () async {
    final dir = Directory.systemTemp.createTempSync('people_book_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = p.join(dir.path, 'v1.db');

    final v1 = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (d, _) => d.execute('''
          CREATE TABLE favourites (
            uuid TEXT PRIMARY KEY, first_name TEXT NOT NULL, last_name TEXT NOT NULL,
            email TEXT NOT NULL, phone TEXT NOT NULL, city TEXT NOT NULL, country TEXT NOT NULL,
            postcode TEXT NOT NULL, nat TEXT NOT NULL, age INTEGER NOT NULL,
            thumbnail TEXT NOT NULL, picture TEXT NOT NULL, birthday INTEGER NOT NULL,
            latitude REAL NOT NULL, longitude REAL NOT NULL, id_value TEXT,
            saved_at INTEGER NOT NULL
          )'''),
      ),
    );
    final row = {...person('old', 'Olga').toMap(), 'saved_at': 1}..remove('note');
    await v1.insert('favourites', row);
    await v1.close();

    final upgraded = await FavouritesDb.open(factory: databaseFactoryFfi, path: path);
    expect(await upgraded.count(), 1);
    await upgraded.updateNote('old', 'still here');
    expect((await upgraded.all()).single.note, 'still here');
    await upgraded.close();
  });
}
