import 'dart:io';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SettingsStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = SettingsStore(await SharedPreferences.getInstance());
  });

  blocTest<PeopleCubit, PeopleState>(
    'load() emits loading then loaded',
    build: () {
      final body = File('test/fixtures/people.json').readAsStringSync();
      final client = MockClient((_) async =>
          http.Response(body, 200, headers: {'content-type': 'application/json; charset=utf-8'}));
      return PeopleCubit(PeopleApi(client: client), store);
    },
    act: (cubit) => cubit.load(),
    expect: () => [isA<PeopleLoading>(), isA<PeopleLoaded>()],
  );
}
