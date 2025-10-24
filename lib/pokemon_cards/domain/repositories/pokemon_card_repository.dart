import 'package:pokemon_carta_tcg/pokemon_cards/domain/entities/pokemon_card.dart';

abstract class PokemonCardRepository {
  Future<List<PokemonCard>> getCards({
    required int page, 
    int pageSize = 20,
    Set<String>? typeFilters,
  });
  Future<PokemonCard> getCardById(String cardId);
}