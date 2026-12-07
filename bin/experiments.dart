// ignore_for_file: avoid_print
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<List> fetch(Map<String, String> query) async {
  final r = await http.get(Uri.https('randomuser.me', '/api/1.4/', query));
  final json = jsonDecode(r.body) as Map<String, dynamic>;
  return json['results'] as List;
}

String names(List l) => l.map((p) => p['name']['first']).join(', ');

Future<void> main() async {
  print('--- with seed, twice');
  print(names(await fetch({'results': '3', 'seed': 'lab12'})));
  print(names(await fetch({'results': '3', 'seed': 'lab12'})));

  print('--- no seed, twice');
  print(names(await fetch({'results': '3'})));
  print(names(await fetch({'results': '3'})));

  print('--- postcode types, nat=us,gb,nl');
  final people = await fetch({'results': '20', 'nat': 'us,gb,nl'});
  final counts = <String, int>{};
  for (final p in people) {
    final key = '${p['nat']}: ${p['location']['postcode'].runtimeType}';
    counts[key] = (counts[key] ?? 0) + 1;
  }
  print(counts);

  print('--- gender=female with seed');
  final f = await fetch({'results': '10', 'seed': 'lab12', 'gender': 'female'});
  print(f.map((p) => p['gender']).toSet());
}