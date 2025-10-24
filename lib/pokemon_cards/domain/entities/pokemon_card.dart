import 'package:equatable/equatable.dart';
import '../../data/models/pokemon_card_model.dart';

class PokemonCard extends Equatable {
  const PokemonCard({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.hp,
    this.supertype,
    this.subtypes,
    this.level,
    this.evolvesFrom,
    this.evolvesTo,
    this.rules,
    this.abilities,
    this.attacks,
    this.weaknesses,
    this.resistances,
    this.retreatCost,
    this.convertedRetreatCost,
    this.set,
    this.number,
    this.artist,
    this.rarity,
    this.flavorText,
    this.nationalPokedexNumbers,
    this.types,
  });

  final String id;
  final String name;
  final String imageUrl;
  final String? hp;
  final String? supertype;
  final List<String>? subtypes;
  final String? level;
  final String? evolvesFrom;
  final List<String>? evolvesTo;
  final List<String>? rules;
  final List<AbilityModel>? abilities;
  final List<AttackModel>? attacks;
  final List<WeaknessModel>? weaknesses;
  final List<ResistanceModel>? resistances;
  final List<String>? retreatCost;
  final int? convertedRetreatCost;
  final SetModel? set;
  final String? number;
  final String? artist;
  final String? rarity;
  final String? flavorText;
  final List<int>? nationalPokedexNumbers;
  final List<String>? types;

  @override
  List<Object?> get props => [
    id, name, imageUrl, hp, supertype, subtypes, level, evolvesFrom,
    evolvesTo, rules, abilities, attacks, weaknesses, resistances,
    retreatCost, convertedRetreatCost, set, number, artist, rarity,
    flavorText, nationalPokedexNumbers, types,
  ];
}

