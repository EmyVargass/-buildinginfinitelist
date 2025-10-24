import 'package:flutter_test/flutter_test.dart';
import 'package:pokemon_carta_tcg/pokemon_cards/data/models/pokemon_card_model.dart';
import 'package:pokemon_carta_tcg/pokemon_cards/domain/entities/pokemon_card.dart';

void main() {
  group('PokemonCardModel', () {
    test('should convert JSON to PokemonCardModel correctly', () {
      // Arrange
      final json = {
        'id': 'xy1-1',
        'name': 'Pikachu',
        'images': {
          'small': 'https://images.pokemontcg.io/xy1/1.png',
          'large': 'https://images.pokemontcg.io/xy1/1_hires.png',
        },
        'hp': '60',
        'supertype': 'Pokémon',
      };

      // Act
      final model = PokemonCardModel.fromJson(json);

      // Assert
      expect(model.id, 'xy1-1');
      expect(model.name, 'Pikachu');
      expect(model.hp, '60');
      expect(model.supertype, 'Pokémon');
      expect(model.images.small, 'https://images.pokemontcg.io/xy1/1.png');
      expect(model.images.large, 'https://images.pokemontcg.io/xy1/1_hires.png');
    });

    test('should convert PokemonCardModel to PokemonCard entity correctly', () {
      // Arrange
      final json = {
        'id': 'xy1-1',
        'name': 'Pikachu',
        'images': {
          'small': 'https://images.pokemontcg.io/xy1/1.png',
          'large': 'https://images.pokemontcg.io/xy1/1_hires.png',
        },
        'hp': '60',
        'supertype': 'Pokémon',
      };

      final model = PokemonCardModel.fromJson(json);

      // Act
      final entity = model.toEntity();

      // Assert
      expect(entity, isA<PokemonCard>());
      expect(entity.id, 'xy1-1');
      expect(entity.name, 'Pikachu');
      expect(entity.hp, '60');
      expect(entity.supertype, 'Pokémon');
      expect(entity.imageUrl, 'https://images.pokemontcg.io/xy1/1_hires.png');
    });
  });
}