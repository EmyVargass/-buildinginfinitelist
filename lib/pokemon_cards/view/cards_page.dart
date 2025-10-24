import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../presentation/bloc/pokemon_card_bloc.dart';
import '../../dependency_injection.dart';
import 'cards_view.dart';

class CardsPage extends StatelessWidget {
  const CardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PokemonCardBloc(
        pokemonCardRepository: DependencyInjection.pokemonCardRepository,
      )..add(CardsFetched()),
      child: const CardsView(),
    );
  }
}