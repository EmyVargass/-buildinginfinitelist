import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../dependency_injection.dart';
import '../presentation/bloc/card_detail_bloc.dart';
import 'card_detail_view.dart';

class CardDetailPage extends StatelessWidget {
  const CardDetailPage({required this.cardId, super.key});

  final String cardId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CardDetailBloc(
        pokemonCardRepository: DependencyInjection.pokemonCardRepository,
      )..add(CardDetailFetched(cardId)),
      child: const CardDetailView(),
    );
  }
}