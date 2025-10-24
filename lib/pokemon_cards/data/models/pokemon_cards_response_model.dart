import 'pokemon_card_model.dart';

/// Modelo que representa la respuesta completa de la API de Pokémon TCG
/// La API devuelve los datos en un formato específico con metadatos
class PokemonCardsResponseModel {
  const PokemonCardsResponseModel({
    required this.data,
    required this.page,
    required this.pageSize,
    required this.count,
    required this.totalCount,
  });

  factory PokemonCardsResponseModel.fromJson(Map<String, dynamic> json) {
    return PokemonCardsResponseModel(
      data: (json['data'] as List<dynamic>)
          .map((cardJson) => PokemonCardModel.fromJson(cardJson as Map<String, dynamic>))
          .toList(),
      page: json['page'] as int,
      pageSize: json['pageSize'] as int,
      count: json['count'] as int,
      totalCount: json['totalCount'] as int,
    );
  }

  /// Lista de cartas en la respuesta actual
  final List<PokemonCardModel> data;
  
  /// Página actual
  final int page;
  
  /// Tamaño de página
  final int pageSize;
  
  /// Número de elementos en esta página
  final int count;
  
  /// Número total de elementos disponibles
  final int totalCount;

  /// Convierte el modelo a JSON para serialización
  Map<String, dynamic> toJson() {
    return {
      'data': data.map((card) => card.toJson()).toList(),
      'page': page,
      'pageSize': pageSize,
      'count': count,
      'totalCount': totalCount,
    };
  }
}