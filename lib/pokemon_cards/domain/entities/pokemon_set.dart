import 'package:equatable/equatable.dart';

/// Entidad que representa un conjunto o expansión de cartas Pokémon
class PokemonSet extends Equatable {
  const PokemonSet({
    required this.id,
    required this.name,
    required this.series,
    required this.totalCards,
    required this.releaseDate,
    this.logoUrl,
    this.symbolUrl,
    this.ptcgoCode,
  });

  /// Identificador único del set
  final String id;
  
  /// Nombre del conjunto (ej: 'Base Set', 'Jungle', 'Fossil')
  final String name;
  
  /// Serie a la que pertenece (ej: 'Base', 'Neo', 'EX')
  final String series;
  
  /// Número total de cartas en el conjunto
  final int totalCards;
  
  /// Fecha de lanzamiento del conjunto
  final DateTime releaseDate;
  
  /// URL del logo del conjunto
  final String? logoUrl;
  
  /// URL del símbolo del conjunto
  final String? symbolUrl;
  
  /// Código para Pokémon Trading Card Game Online
  final String? ptcgoCode;

  @override
  List<Object?> get props => [
        id,
        name,
        series,
        totalCards,
        releaseDate,
        logoUrl,
        symbolUrl,
        ptcgoCode,
      ];

  @override
  String toString() {
    return 'PokemonSet(id: $id, name: $name, series: $series, totalCards: $totalCards)';
  }
}