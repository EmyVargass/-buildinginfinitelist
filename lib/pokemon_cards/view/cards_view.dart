import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pokemon_carta_tcg/pokemon_cards/presentation/presentation.dart';
import '../../dependency_injection.dart';
import '../domain/entities/pokemon_card.dart';
import 'widgets/filter_drawer.dart';

class CardsView extends StatefulWidget {
  const CardsView({super.key});

  @override
  State<CardsView> createState() => _CardsViewState();
}

class _CardsViewState extends State<CardsView> with TickerProviderStateMixin {
  final _pageController = PageController();
  int _currentIndex = 0;
  double _currentPageValue = 0.0;
  bool _isForward = true;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onPageChanged);
    _currentPageValue = _pageController.initialPage.toDouble();
    
    // Configurar modo inmersivo para ocultar la barra de navegación del sistema
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
      overlays: [SystemUiOverlay.top], // Solo mantener la barra de estado
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'PokéCard Dex',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.black.withOpacity(0.4),
        elevation: 0,
        foregroundColor: Colors.white,
        actions: [
          BlocBuilder<PokemonCardBloc, PokemonCardState>(
            builder: (context, state) {
              return PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onSelected: (String value) {
                  if (value == 'clear_cache') {
                    _showClearCacheDialog(context);
                  } else if (value == 'filters') {
                    Scaffold.of(context).openDrawer();
                  }
                },
                itemBuilder: (BuildContext context) => [
                  PopupMenuItem<String>(
                    value: 'filters',
                    child: Row(
                      children: [
                        Stack(
                          children: [
                            const Icon(Icons.filter_list),
                            if (state.activeFilters.isNotEmpty)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 12,
                                    minHeight: 12,
                                  ),
                                  child: Text(
                                    '${state.activeFilters.length}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        const Text('Filtros'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'clear_cache',
                    child: Row(
                      children: [
                        Icon(Icons.clear_all),
                        SizedBox(width: 8),
                        Text('Limpiar caché'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      drawer: const FilterDrawer(),
      body: BlocBuilder<PokemonCardBloc, PokemonCardState>(
        builder: (context, state) {
          switch (state.status) {
            case PokemonCardStatus.failure:
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error, size: 64, color: Colors.red),
                    SizedBox(height: 16),
                    Text('Fallo al obtener las cartas'),
                  ],
                ),
              );
            case PokemonCardStatus.success:
              if (state.cards.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No se encontraron cartas'),
                    ],
                  ),
                );
              }
              return _buildCardCarousel(context, state);
            case PokemonCardStatus.initial:
              return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    // Restaurar el modo normal del sistema UI
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: SystemUiOverlay.values,
    );
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged() {
    final currentPage = _pageController.page?.round() ?? 0;
    final pageValue = _pageController.page ?? 0.0;
    
    if (currentPage != _currentIndex) {
      setState(() {
        _isForward = currentPage > _currentIndex;
        _currentIndex = currentPage;
        _currentPageValue = pageValue;
      });
      
      // Auto-load more cards when near the end
      final bloc = context.read<PokemonCardBloc>();
      final state = bloc.state;
      if (currentPage >= state.cards.length - 3 && !state.hasReachedMax) {
        bloc.add(CardsFetched());
      }
    } else {
      setState(() {
        _currentPageValue = pageValue;
      });
    }
  }

  Widget _buildCardCarousel(BuildContext context, PokemonCardState state) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<PokemonCardBloc>().add(CardsRefreshed());
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: Stack(
        children: [
          // Carrusel principal de cartas
          PageView.builder(
            controller: _pageController,
            itemCount: state.cards.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
              
              // Cargar más cartas cuando estemos cerca del final
              if (index >= state.cards.length - 3 && !state.hasReachedMax) {
                context.read<PokemonCardBloc>().add(CardsFetched());
              }
            },
            itemBuilder: (context, index) {
              final card = state.cards[index];
              return _buildAnimatedCard(context, card, index, state.cards.length);
            },
          ),
        

        

        ],
      ),
    );
  }





  void _showClearCacheDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Limpiar caché'),
          content: const Text(
            '¿Estás seguro de que quieres limpiar todo el caché? '
            'Esto eliminará todas las cartas guardadas localmente y será necesario '
            'descargarlas nuevamente desde el servidor.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _clearCache(context);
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
        builder: (BuildContext context) {
          return const Dialog(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 16),
                  Text('Limpiando caché...'),
                ],
              ),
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

      // Recargar las cartas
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
      // Cerrar el diálogo de carga si hay error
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

  Widget _buildAnimatedCard(BuildContext context, PokemonCard card, int index, int totalCards) {
    // Calcular la diferencia entre la página actual y este índice
    double pageDelta = _currentPageValue - index;
    
    // Determinar si esta carta está siendo animada
    bool isAnimating = pageDelta.abs() <= 1.0;
    
    if (!isAnimating) {
      // Si no está animando, mostrar la carta normal
      return _buildStaticCard(context, card, index, totalCards);
    }
    
    // Animación de doblado de carta
    double rotationY = 0.0;
    double scale = 1.0;
    double opacity = 1.0;
    double translateX = 0.0;
    double translateZ = 0.0;
    
    if (pageDelta > 0) {
      // Carta que se va (hacia la izquierda)
      rotationY = pageDelta * 0.5; // Rotación hacia la derecha
      scale = 1.0 - (pageDelta * 0.2);
      opacity = 1.0 - (pageDelta * 0.3);
      translateX = pageDelta * 100;
      translateZ = -pageDelta * 50;
    } else if (pageDelta < 0) {
      // Carta que viene (desde la derecha)
      rotationY = pageDelta * 0.5; // Rotación hacia la izquierda
      scale = 1.0 + (pageDelta * 0.2);
      opacity = 1.0 + (pageDelta * 0.3);
      translateX = pageDelta * 100;
      translateZ = pageDelta * 50;
    }
    
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001) // Perspectiva
        ..translate(translateX, 0.0, translateZ)
        ..rotateY(rotationY)
        ..scale(scale),
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: _buildStaticCard(context, card, index, totalCards),
      ),
    );
  }
  
  Widget _buildStaticCard(BuildContext context, PokemonCard card, int index, int totalCards) {
    return GestureDetector(
      onTap: () {
        // Navegar a detalles de la carta
        context.push('/card/${card.id}');
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 16),
            
            // Imagen de la carta a pantalla completa
            Expanded(
              child: Hero(
                tag: 'card_${card.id}',
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      card.imageUrl,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Center(
                            child: Icon(Icons.error, size: 50),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Información de la carta
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [


                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
