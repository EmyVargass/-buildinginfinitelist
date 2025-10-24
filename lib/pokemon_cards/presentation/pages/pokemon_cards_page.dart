import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../dependency_injection.dart';
import '../bloc/pokemon_card_bloc.dart';
import '../widgets/widgets.dart';

class PokemonCardsPage extends StatelessWidget {
  const PokemonCardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokémon TCG Cards'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'clear_cache') {
                _showClearCacheDialog(context);
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'clear_cache',
                child: Row(
                  children: [
                    Icon(Icons.clear_all),
                    SizedBox(width: 8),
                    Text('Limpiar Caché'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: BlocProvider(
        create: (_) => PokemonCardBloc(
          pokemonCardRepository: DependencyInjection.pokemonCardRepository,
        )..add(CardsFetched()),
        child: const PokemonCardsList(),
      ),
    );
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Limpiar Caché'),
          content: const Text(
            '¿Estás seguro de que quieres limpiar toda la información guardada en caché? '
            'Esto eliminará todos los datos almacenados localmente y será necesario '
            'descargar la información nuevamente.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await _clearCache(context);
              },
              child: const Text('Limpiar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _clearCache(BuildContext context) async {
    try {
      // Mostrar indicador de carga
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) {
          return const AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('Limpiando caché...'),
              ],
            ),
          );
        },
      );

      // Limpiar el caché
      await DependencyInjection.clearCache();

      // Cerrar el diálogo de carga
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // Recargar los datos
      if (context.mounted) {
        context.read<PokemonCardBloc>().add(CardsRefreshed());
      }

      // Mostrar mensaje de éxito
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Caché limpiado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // Cerrar el diálogo de carga si está abierto
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // Mostrar mensaje de error
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al limpiar caché: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

class PokemonCardsList extends StatefulWidget {
  const PokemonCardsList({super.key});

  @override
  State<PokemonCardsList> createState() => _PokemonCardsListState();
}

class _PokemonCardsListState extends State<PokemonCardsList> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PokemonCardBloc, PokemonCardState>(
      builder: (context, state) {
        switch (state.status) {
          case PokemonCardStatus.failure:
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Failed to fetch Pokémon cards',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Please check your internet connection and try again.',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          case PokemonCardStatus.success:
            if (state.cards.isEmpty) {
              return const Center(
                child: Text(
                  'No Pokémon cards found.',
                  style: TextStyle(fontSize: 18),
                ),
              );
            }
            return ListView.builder(
              controller: _scrollController,
              itemBuilder: (BuildContext context, int index) {
                if (index >= state.cards.length) {
                  return const BottomLoader();
                }
                final card = state.cards[index];
                return CardListItem(card: card);
              },
              itemCount: state.hasReachedMax
                  ? state.cards.length
                  : state.cards.length + 1,
            );
          case PokemonCardStatus.initial:
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Loading Pokémon cards...',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            );
        }
      },
    );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) context.read<PokemonCardBloc>().add(CardsFetched());
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }
}