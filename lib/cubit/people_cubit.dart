import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/people_api.dart';
import '../data/settings_store.dart';
import '../models/person.dart';

sealed class PeopleState {
  const PeopleState();
}

final class PeopleLoading extends PeopleState {
  const PeopleLoading();
}

final class PeopleError extends PeopleState {
  const PeopleError(this.message);
  final String message;
}

final class PeopleLoaded extends PeopleState {
  const PeopleLoaded(this.people, {required this.seed, required this.page, this.loadingMore = false});
  final List<Person> people;
  final String seed;
  final int page;
  final bool loadingMore;
}

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api, this._settings) : super(const PeopleLoading());

  final PeopleApi _api;
  final SettingsStore _settings;

  /// Every load() bumps this; an answer that arrives for an older request is dropped.
  int _token = 0;

  /// Uses the stored seed, page size and nationalities. Retry calls this with no argument,
  /// so the seed stays the same. [silent] keeps the current list on screen (pull to refresh).
  Future<void> load({String? seed, bool silent = false}) async {
    final token = ++_token;
    final useSeed = seed ?? _settings.seed;
    if (!silent) emit(const PeopleLoading());
    try {
      final page = await _api.getPeople(
        seed: useSeed,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );
      if (isClosed || token != _token) return;
      emit(PeopleLoaded(page.people, seed: page.seed, page: page.page));
    } on ApiException catch (e) {
      if (isClosed || token != _token) return;
      emit(PeopleError(e.message));
    }
  }

  /// Pull to refresh = a new seed = new people. The new seed is saved first.
  Future<void> refresh() async {
    final seed = DateTime.now().millisecondsSinceEpoch.toString();
    await _settings.setSeed(seed);
    await load(seed: seed, silent: state is PeopleLoaded);
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! PeopleLoaded || current.loadingMore) return;
    final token = _token;
    emit(PeopleLoaded(current.people, seed: current.seed, page: current.page, loadingMore: true));
    try {
      final next = await _api.getPeople(
        seed: current.seed,
        page: current.page + 1,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );
      if (isClosed || token != _token) return;
      emit(PeopleLoaded([...current.people, ...next.people], seed: current.seed, page: next.page));
    } on ApiException {
      if (isClosed || token != _token) return;
      emit(PeopleLoaded(current.people, seed: current.seed, page: current.page));
    }
  }
}
