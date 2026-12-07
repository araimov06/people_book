import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/favourites_db.dart';
import '../models/person.dart';

class FavouritesState {
  const FavouritesState({
    this.people = const [],
    this.uuids = const {},
    this.query = '',
    this.count = 0,
    this.loading = true,
  });

  final List<Person> people; // what the screen shows (filtered by query)
  final Set<String> uuids; // every favourite, for the stars
  final String query;
  final int count; // total favourites in the table
  final bool loading;

  FavouritesState copyWith({List<Person>? people, Set<String>? uuids, String? query, int? count, bool? loading}) =>
      FavouritesState(
        people: people ?? this.people,
        uuids: uuids ?? this.uuids,
        query: query ?? this.query,
        count: count ?? this.count,
        loading: loading ?? this.loading,
      );
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesState());

  final FavouritesDb _db;

  Future<void> load({String? query}) async {
    final q = (query ?? state.query).trim();
    final people = q.isEmpty ? await _db.all() : await _db.search(q);
    final uuids = await _db.uuids();
    final count = await _db.count();
    if (isClosed) return;
    emit(FavouritesState(people: people, uuids: uuids, query: q, count: count, loading: false));
  }

  Future<void> toggle(Person person) async {
    if (state.uuids.contains(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> remove(String uuid) async {
    // Update the screen in the same frame, as Dismissible requires, then touch the database.
    emit(state.copyWith(
      people: state.people.where((p) => p.uuid != uuid).toList(),
      uuids: {...state.uuids}..remove(uuid),
      count: state.count - 1,
    ));
    await _db.remove(uuid);
    await load();
  }

  Future<void> updateNote(String uuid, String note) async {
    final text = note.trim();
    await _db.updateNote(uuid, text.isEmpty ? null : text);
    await load();
  }
}
