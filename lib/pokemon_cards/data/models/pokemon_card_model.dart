import '../../domain/entities/pokemon_card.dart';

class PokemonCardModel {
  const PokemonCardModel({
    required this.id,
    required this.name,  
    required this.images,
    this.hp,
    this.supertype,
    this.subtypes,
    this.level,
    this.evolvesFrom,
    this.evolvesTo,
    this.rules,
    this.ancientTrait,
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
    this.legalities,
    this.regulationMark,
    this.types,
  });

  factory PokemonCardModel.fromJson(Map<String, dynamic> json) {
    return PokemonCardModel(
      id: json['id'] as String,
      name: json['name'] as String,
      images: CardImagesModel.fromJson(json['images'] as Map<String, dynamic>),
      hp: json['hp'] as String?,
      supertype: json['supertype'] as String?,
      subtypes: (json['subtypes'] as List<dynamic>?)?.map((e) => e as String).toList(),
      level: json['level'] as String?,
      evolvesFrom: json['evolvesFrom'] as String?,
      evolvesTo: (json['evolvesTo'] as List<dynamic>?)?.map((e) => e as String).toList(),
      rules: (json['rules'] as List<dynamic>?)?.map((e) => e as String).toList(),
      ancientTrait: json['ancientTrait'] != null ? AncientTraitModel.fromJson(json['ancientTrait'] as Map<String, dynamic>) : null,
      abilities: (json['abilities'] as List<dynamic>?)?.map((e) => AbilityModel.fromJson(e as Map<String, dynamic>)).toList(),
      attacks: (json['attacks'] as List<dynamic>?)?.map((e) => AttackModel.fromJson(e as Map<String, dynamic>)).toList(),
      weaknesses: (json['weaknesses'] as List<dynamic>?)?.map((e) => WeaknessModel.fromJson(e as Map<String, dynamic>)).toList(),
      resistances: (json['resistances'] as List<dynamic>?)?.map((e) => ResistanceModel.fromJson(e as Map<String, dynamic>)).toList(),
      retreatCost: (json['retreatCost'] as List<dynamic>?)?.map((e) => e as String).toList(),
      convertedRetreatCost: json['convertedRetreatCost'] as int?,
      set: json['set'] != null ? SetModel.fromJson(json['set'] as Map<String, dynamic>) : null,
      number: json['number'] as String?,
      artist: json['artist'] as String?,
      rarity: json['rarity'] as String?,
      flavorText: json['flavorText'] as String?,
      nationalPokedexNumbers: (json['nationalPokedexNumbers'] as List<dynamic>?)?.map((e) => e as int).toList(),
      legalities: json['legalities'] != null ? LegalitiesModel.fromJson(json['legalities'] as Map<String, dynamic>) : null,
      regulationMark: json['regulationMark'] as String?,
      types: (json['types'] as List<dynamic>?)?.map((e) => e as String).toList(),
    );
  }

  final String id;
  final String name;
  final CardImagesModel images;
  final String? hp;
  final String? supertype;
  final List<String>? subtypes;
  final String? level;
  final String? evolvesFrom;
  final List<String>? evolvesTo;
  final List<String>? rules;
  final AncientTraitModel? ancientTrait;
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
  final LegalitiesModel? legalities;
  final String? regulationMark;
  final List<String>? types;

  PokemonCard toEntity() {
    return PokemonCard(
      id: id,
      name: name,
      imageUrl: images.large,
      hp: hp,
      supertype: supertype,
      subtypes: subtypes,
      level: level,
      evolvesFrom: evolvesFrom,
      evolvesTo: evolvesTo,
      rules: rules,
      abilities: abilities,
      attacks: attacks,
      weaknesses: weaknesses,
      resistances: resistances,
      retreatCost: retreatCost,
      convertedRetreatCost: convertedRetreatCost,
      set: set,
      number: number,
      artist: artist,
      rarity: rarity,
      flavorText: flavorText,
      nationalPokedexNumbers: nationalPokedexNumbers,
      types: types,
    );
  }

  /// Convierte el modelo a JSON para serialización
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'images': images.toJson(),
      'hp': hp,
      'supertype': supertype,
      'subtypes': subtypes,
      'level': level,
      'evolvesFrom': evolvesFrom,
      'evolvesTo': evolvesTo,
      'rules': rules,
      'retreatCost': retreatCost,
      'convertedRetreatCost': convertedRetreatCost,
      'number': number,
      'artist': artist,
      'rarity': rarity,
      'flavorText': flavorText,
      'nationalPokedexNumbers': nationalPokedexNumbers,
      'regulationMark': regulationMark,
      'types': types,
    };
  }
}

class CardImagesModel {
  const CardImagesModel({required this.small, required this.large});

  factory CardImagesModel.fromJson(Map<String, dynamic> json) {
    return CardImagesModel(
      small: json['small'] as String,
      large: json['large'] as String,
    );
  }

  final String small;
  final String large;

  /// Convierte el modelo a JSON para serialización
  Map<String, dynamic> toJson() {
    return {
      'small': small,
      'large': large,
    };
  }
}

// Modelos adicionales para más información de las cartas
class AbilityModel {
  const AbilityModel({
    required this.name,
    required this.text,
    this.type,
  });

  factory AbilityModel.fromJson(Map<String, dynamic> json) {
    return AbilityModel(
      name: json['name'] as String,
      text: json['text'] as String,
      type: json['type'] as String?,
    );
  }

  final String name;
  final String text;
  final String? type;
}

class AttackModel {
  const AttackModel({
    required this.name,
    required this.cost,
    this.convertedEnergyCost,
    this.damage,
    this.text,
  });

  factory AttackModel.fromJson(Map<String, dynamic> json) {
    return AttackModel(
      name: json['name'] as String,
      cost: (json['cost'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      convertedEnergyCost: json['convertedEnergyCost'] as int?,
      damage: json['damage'] as String?,
      text: json['text'] as String?,
    );
  }

  final String name;
  final List<String> cost;
  final int? convertedEnergyCost;
  final String? damage;
  final String? text;
}

class WeaknessModel {
  const WeaknessModel({
    required this.type,
    required this.value,
  });

  factory WeaknessModel.fromJson(Map<String, dynamic> json) {
    return WeaknessModel(
      type: json['type'] as String,
      value: json['value'] as String,
    );
  }

  final String type;
  final String value;
}

class ResistanceModel {
  const ResistanceModel({
    required this.type,
    required this.value,
  });

  factory ResistanceModel.fromJson(Map<String, dynamic> json) {
    return ResistanceModel(
      type: json['type'] as String,
      value: json['value'] as String,
    );
  }

  final String type;
  final String value;
}

class SetModel {
  const SetModel({
    required this.id,
    required this.name,
    required this.series,
    this.printedTotal,
    this.total,
    this.releaseDate,
    this.updatedAt,
    this.images,
  });

  factory SetModel.fromJson(Map<String, dynamic> json) {
    return SetModel(
      id: json['id'] as String,
      name: json['name'] as String,
      series: json['series'] as String,
      printedTotal: json['printedTotal'] as int?,
      total: json['total'] as int?,
      releaseDate: json['releaseDate'] as String?,
      updatedAt: json['updatedAt'] as String?,
      images: json['images'] != null ? SetImagesModel.fromJson(json['images'] as Map<String, dynamic>) : null,
    );
  }

  final String id;
  final String name;
  final String series;
  final int? printedTotal;
  final int? total;
  final String? releaseDate;
  final String? updatedAt;
  final SetImagesModel? images;
}

class SetImagesModel {
  const SetImagesModel({
    required this.symbol,
    required this.logo,
  });

  factory SetImagesModel.fromJson(Map<String, dynamic> json) {
    return SetImagesModel(
      symbol: json['symbol'] as String,
      logo: json['logo'] as String,
    );
  }

  final String symbol;
  final String logo;
}

class LegalitiesModel {
  const LegalitiesModel({
    this.unlimited,
    this.standard,
    this.expanded,
  });

  factory LegalitiesModel.fromJson(Map<String, dynamic> json) {
    return LegalitiesModel(
      unlimited: json['unlimited'] as String?,
      standard: json['standard'] as String?,
      expanded: json['expanded'] as String?,
    );
  }

  final String? unlimited;
  final String? standard;
  final String? expanded;
}

class AncientTraitModel {
  const AncientTraitModel({
    required this.name,
    required this.text,
  });

  factory AncientTraitModel.fromJson(Map<String, dynamic> json) {
    return AncientTraitModel(
      name: json['name'] as String,
      text: json['text'] as String,
    );
  }

  final String name;
  final String text;
}