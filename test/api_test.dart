import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  test('a 200 answer with an error key throws ApiException', () {
    final api = PeopleApi(client: MockClient((_) async => http.Response('{"error": "down"}', 200)));
    expect(api.getPeople(seed: 'x'), throwsA(isA<ApiException>()));
  });

  test('a non-200 status throws ApiException', () {
    final api = PeopleApi(client: MockClient((_) async => http.Response('nope', 503)));
    expect(api.getPeople(seed: 'x'), throwsA(isA<ApiException>()));
  });

  test('invalid JSON throws ApiException', () {
    final api = PeopleApi(client: MockClient((_) async => http.Response('<html>', 200)));
    expect(api.getPeople(seed: 'x'), throwsA(isA<ApiException>()));
  });
}
