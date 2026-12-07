import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({super.key, required this.person, this.onTap});

  final Person person;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final note = person.note;
    return ListTile(
      onTap: onTap,
      leading: ClipOval(
        child: Image.network(
          person.thumbnail,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const SizedBox(width: 48, height: 48, child: Icon(Icons.person)),
        ),
      ),
      title: Text(person.fullName),
      subtitle: Text(
        '${person.city}, ${person.country} · ${person.nat}'
        '${note == null ? '' : '\n📝 $note'}',
      ),
      isThreeLine: note != null,
      trailing: BlocBuilder<FavouritesCubit, FavouritesState>(
        buildWhen: (a, b) => a.uuids.contains(person.uuid) != b.uuids.contains(person.uuid),
        builder: (context, state) {
          final fav = state.uuids.contains(person.uuid);
          return IconButton(
            tooltip: fav ? 'Remove favourite' : 'Add favourite',
            icon: Icon(fav ? Icons.star : Icons.star_border, color: fav ? Colors.amber : null),
            onPressed: () => context.read<FavouritesCubit>().toggle(person),
          );
        },
      ),
    );
  }
}
