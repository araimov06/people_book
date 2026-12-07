import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/person_tile.dart';
import 'details_screen.dart';
import 'favourites_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, Settings>(
      // page size or nationalities changed -> reload the list
      listenWhen: (a, b) => a.pageSize != b.pageSize || !listEquals(a.nationalities, b.nationalities),
      listener: (context, _) => context.read<PeopleCubit>().load(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('People Book'),
          actions: [
            IconButton(
              tooltip: 'Favourites',
              icon: const Icon(Icons.star),
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const FavouritesScreen())),
            ),
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(Icons.settings),
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
            ),
          ],
        ),
        body: BlocBuilder<PeopleCubit, PeopleState>(
          builder: (context, state) => switch (state) {
            PeopleLoading() => const Center(child: CircularProgressIndicator()),
            PeopleError(:final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off, size: 48),
                      const SizedBox(height: 12),
                      Text(message, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => context.read<PeopleCubit>().load(), // same seed
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            PeopleLoaded() => _PeopleList(state: state),
          },
        ),
      ),
    );
  }
}

class _PeopleList extends StatelessWidget {
  const _PeopleList({required this.state});
  final PeopleLoaded state;

  @override
  Widget build(BuildContext context) {
    final people = state.people;
    return RefreshIndicator(
      onRefresh: () => context.read<PeopleCubit>().refresh(), // new seed
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: people.length + 1,
        itemBuilder: (context, i) {
          if (i == people.length) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: state.loadingMore
                    ? const CircularProgressIndicator()
                    : OutlinedButton(
                        onPressed: () => context.read<PeopleCubit>().loadMore(),
                        child: Text('Load more (${people.length} shown)'),
                      ),
              ),
            );
          }
          final person = people[i];
          return PersonTile(
            person: person,
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => DetailsScreen(person: person))),
          );
        },
      ),
    );
  }
}
