import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../presentation/bloc/pokemon_card_bloc.dart';

class FilterDrawer extends StatelessWidget {
  const FilterDrawer({super.key});

  static const _pokemonTypes = [
    'Colorless',
    'Fire',
    'Water',
    'Lightning',
    'Grass',
    'Psychic',
    'Fighting',
    'Darkness',
    'Metal',
    'Dragon',
    'Fairy',
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).primaryColor,
              child: const Text(
                'Filter by Type',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<PokemonCardBloc, PokemonCardState>(
                builder: (context, state) {
                  return ListView(
                    children: [
                      // Clear All Filters
                      if (state.activeFilters.isNotEmpty)
                        ListTile(
                          leading: const Icon(Icons.clear_all),
                          title: const Text('Clear All Filters'),
                          onTap: () {
                            context.read<PokemonCardBloc>().add(
                                  const FilterChanged({}),
                                );
                          },
                        ),
                      const Divider(),
                      // Type Filters
                      ...(_pokemonTypes.map((type) {
                        final isSelected = state.activeFilters.contains(type);
                        return CheckboxListTile(
                          title: Text(type),
                          value: isSelected,
                          onChanged: (bool? value) {
                            final newFilters = Set<String>.from(state.activeFilters);
                            if (value == true) {
                              newFilters.add(type);
                            } else {
                              newFilters.remove(type);
                            }
                            context.read<PokemonCardBloc>().add(
                                  FilterChanged(newFilters),
                                );
                          },
                          secondary: _getTypeIcon(type),
                        );
                      }).toList()),
                    ],
                  );
                },
              ),
            ),
            // Filter Status
            BlocBuilder<PokemonCardBloc, PokemonCardState>(
              builder: (context, state) {
                if (state.activeFilters.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'No filters applied',
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Colors.grey,
                      ),
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    '${state.activeFilters.length} filter(s) applied',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _getTypeIcon(String type) {
    final color = _getTypeColor(type);
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Icon(
        _getTypeIconData(type),
        size: 14,
        color: Colors.white,
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'Fire':
        return Colors.red.shade600;
      case 'Water':
        return Colors.blue.shade600;
      case 'Lightning':
        return Colors.yellow.shade600;
      case 'Grass':
        return Colors.green.shade600;
      case 'Psychic':
        return Colors.purple.shade600;
      case 'Fighting':
        return Colors.brown.shade600;
      case 'Darkness':
        return Colors.grey.shade800;
      case 'Metal':
        return Colors.grey.shade600;
      case 'Dragon':
        return Colors.indigo.shade600;
      case 'Fairy':
        return Colors.pink.shade600;
      default: // Colorless
        return Colors.grey.shade500;
    }
  }

  IconData _getTypeIconData(String type) {
    switch (type) {
      case 'Fire':
        return Icons.local_fire_department;
      case 'Water':
        return Icons.water_drop;
      case 'Lightning':
        return Icons.flash_on;
      case 'Grass':
        return Icons.eco;
      case 'Psychic':
        return Icons.psychology;
      case 'Fighting':
        return Icons.sports_mma;
      case 'Darkness':
        return Icons.nightlight;
      case 'Metal':
        return Icons.hardware;
      case 'Dragon':
        return Icons.pets;
      case 'Fairy':
        return Icons.auto_awesome;
      default: // Colorless
        return Icons.circle;
    }
  }
}