import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.person});

  final Person person; // passed from the list: no second request

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final b = person.birthday;
    return Scaffold(
      appBar: AppBar(
        title: Text(person.fullName),
        actions: [
          BlocBuilder<FavouritesCubit, FavouritesState>(
            builder: (context, state) {
              final fav = state.uuids.contains(person.uuid);
              return IconButton(
                tooltip: fav ? 'Remove favourite' : 'Add favourite',
                icon: Icon(fav ? Icons.star : Icons.star_border, color: fav ? Colors.amber : null),
                onPressed: () => context.read<FavouritesCubit>().toggle(person),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipOval(
              child: Image.network(
                person.picture,
                width: 160,
                height: 160,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const SizedBox(width: 160, height: 160, child: Icon(Icons.person, size: 96)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(child: Text(person.fullName, style: Theme.of(context).textTheme.headlineSmall)),
          const SizedBox(height: 8),
          ListTile(leading: const Icon(Icons.email), title: Text(person.email)),
          ListTile(leading: const Icon(Icons.phone), title: Text(person.phone)),
          ListTile(
            leading: const Icon(Icons.home),
            title: Text('${person.city}, ${person.country}'),
            subtitle: Text('Postcode ${person.postcode} · ${person.nat}'),
          ),
          ListTile(
            leading: const Icon(Icons.cake),
            title: Text('${b.year}-${_two(b.month)}-${_two(b.day)}'),
            subtitle: Text('${person.age} years old'),
          ),
          ListTile(
            leading: const Icon(Icons.place),
            title: Text('${person.latitude}, ${person.longitude}'),
            subtitle: const Text('Latitude, longitude'),
          ),
        ],
      ),
    );
  }
}
