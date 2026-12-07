import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

Map<String, dynamic> rawPerson({Object postcode = 12345, Object? idValue}) => {
      'name': {'title': 'Mr', 'first': 'Test', 'last': 'Person'},
      'location': {
        'city': 'Town',
        'country': 'Land',
        'postcode': postcode,
        'coordinates': {'latitude': '-69.8246', 'longitude': '134.8719'},
      },
      'email': 't@example.com',
      'login': {'uuid': 'u-1'},
      'dob': {'date': '1990-01-01T00:00:00.000Z', 'age': 36},
      'phone': '123',
      'id': {'name': 'X', 'value': idValue},
      'picture': {'large': 'l', 'thumbnail': 't'},
      'nat': 'US',
    };

void main() {
  test('fixture gives three people with String postcode and double coordinates', () {
    final json = jsonDecode(File('test/fixtures/people.json').readAsStringSync()) as Map<String, dynamic>;
    final page = PeoplePage.fromJson(json);
    expect(page.people, hasLength(3));
    expect(page.seed, 'lab12');
    expect(page.page, 1);
    for (final p in page.people) {
      expect(p.postcode, isA<String>());
      expect(p.latitude, isA<double>());
      expect(p.longitude, isA<double>());
    }
  });

  test('numeric postcode and null id.value do not crash', () {
    final p = Person.fromJson(rawPerson(postcode: 12345, idValue: null));
    expect(p.postcode, '12345');
    expect(p.idValue, isNull);
    expect(p.latitude, -69.8246);
  });
}
