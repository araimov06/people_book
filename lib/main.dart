import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // plugins need the binding first
  final prefs = await SharedPreferences.getInstance();
  final db = await FavouritesDb.open();
  runApp(PeopleBookApp(settings: SettingsStore(prefs), favourites: db, api: PeopleApi()));
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({super.key, required this.settings, required this.favourites, required this.api});

  final SettingsStore settings;
  final FavouritesDb favourites;
  final PeopleApi api;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: api),
        RepositoryProvider.value(value: settings),
        RepositoryProvider.value(value: favourites),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit(settings)),
          BlocProvider(create: (_) => PeopleCubit(api, settings)..load()),
          BlocProvider(create: (_) => FavouritesCubit(favourites)..load()),
        ],
        child: BlocBuilder<SettingsCubit, Settings>(
          buildWhen: (a, b) => a.darkMode != b.darkMode,
          builder: (context, s) => MaterialApp(
            title: 'People Book',
            theme: ThemeData(colorSchemeSeed: Colors.indigo),
            darkTheme: ThemeData(colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
            themeMode: s.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const PeopleScreen(),
          ),
        ),
      ),
    );
  }
}
