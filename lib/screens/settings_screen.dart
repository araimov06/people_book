import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _sizes = [10, 20, 50];
  static const _nats = ['us', 'gb', 'fr', 'de', 'es', 'nl', 'dk', 'ch'];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, s) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              title: const Text('Dark mode'),
              value: s.darkMode,
              onChanged: cubit.setDarkMode,
            ),
            const SizedBox(height: 16),
            Text('People per page', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: [for (final n in _sizes) ButtonSegment(value: n, label: Text('$n'))],
              selected: {s.pageSize},
              onSelectionChanged: (set) => cubit.setPageSize(set.first),
            ),
            const SizedBox(height: 24),
            Text('Nationalities (none selected = all)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final code in _nats)
                  FilterChip(
                    label: Text(code.toUpperCase()),
                    selected: s.nationalities.contains(code),
                    onSelected: (_) => cubit.toggleNationality(code),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              icon: const Icon(Icons.restore),
              label: const Text('Reset'),
              onPressed: () async {
                final people = context.read<PeopleCubit>();
                await cubit.reset();
                people.load(); // reset also forgets the seed, so this is a fresh list
              },
            ),
          ],
        ),
      ),
    );
  }
}
