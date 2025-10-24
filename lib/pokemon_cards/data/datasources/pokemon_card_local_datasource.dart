import 'dart:convert';
import 'dart:developer';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';

/// Contrato abstracto para el datasource local de cartas Pokémon
abstract class PokemonCardLocalDataSource {
  /// Obtiene cartas desde el caché local
  Future<PokemonCardsResponseModel?> getCachedCards(String cacheKey);
  
  /// Guarda cartas en el caché local
  Future<void> cacheCards(String cacheKey, PokemonCardsResponseModel cards);
  
  /// Obtiene una carta específica desde el caché local
  Future<PokemonCardModel?> getCachedCard(String cardId);
  
  /// Guarda una carta específica en el caché local
  Future<void> cacheCard(String cardId, PokemonCardModel card);
  
  /// Limpia todo el caché
  Future<void> clearCache();
  
  /// Verifica si hay datos en caché para una clave específica
  Future<bool> hasCachedData(String cacheKey);
  
  /// Obtiene la fecha de la última actualización del caché
  Future<DateTime?> getCacheTimestamp(String cacheKey);
  
  /// Obtiene cartas desde el archivo JSON local como respaldo
  Future<PokemonCardsResponseModel?> getCardsFromLocalJson({
    required int page,
    int pageSize = 20,
    Set<String>? typeFilters,
  });
  
  /// Obtiene una carta específica desde el archivo JSON local
  Future<PokemonCardModel?> getCardFromLocalJson(String cardId);
}

/// Implementación concreta del datasource local usando SharedPreferences
class PokemonCardLocalDataSourceImpl implements PokemonCardLocalDataSource {
  static const String _cardsPrefix = 'pokemon_cards_';
  static const String _cardPrefix = 'pokemon_card_';
  static const String _timestampPrefix = 'timestamp_';
  static const String _cacheVersion = 'v1_'; // Para invalidar caché si cambia la estructura
  
  @override
  Future<PokemonCardsResponseModel?> getCachedCards(String cacheKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final fullKey = _cacheVersion + _cardsPrefix + _generateCacheKey(cacheKey);
      final cachedData = prefs.getString(fullKey);
      
      if (cachedData != null) {
        final jsonData = json.decode(cachedData) as Map<String, dynamic>;
        log('Cache hit for key: $fullKey');
        return PokemonCardsResponseModel.fromJson(jsonData);
      }
      
      log('Cache miss for key: $fullKey');
      return null;
    } catch (e) {
      log('Error reading from cache: $e');
      return null;
    }
  }

  @override
  Future<void> cacheCards(String cacheKey, PokemonCardsResponseModel cards) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final fullKey = _cacheVersion + _cardsPrefix + _generateCacheKey(cacheKey);
      final timestampKey = _cacheVersion + _timestampPrefix + _generateCacheKey(cacheKey);
      
      // Convertir a JSON y guardar
      final jsonData = json.encode(cards.toJson());
      await prefs.setString(fullKey, jsonData);
      
      // Guardar timestamp
      await prefs.setString(timestampKey, DateTime.now().toIso8601String());
      
      log('Cached data for key: $fullKey');
    } catch (e) {
      log('Error caching data: $e');
    }
  }

  @override
  Future<PokemonCardModel?> getCachedCard(String cardId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final fullKey = _cacheVersion + _cardPrefix + cardId;
      final cachedData = prefs.getString(fullKey);
      
      if (cachedData != null) {
        final jsonData = json.decode(cachedData) as Map<String, dynamic>;
        log('Cache hit for card: $cardId');
        return PokemonCardModel.fromJson(jsonData);
      }
      
      log('Cache miss for card: $cardId');
      return null;
    } catch (e) {
      log('Error reading card from cache: $e');
      return null;
    }
  }

  @override
  Future<void> cacheCard(String cardId, PokemonCardModel card) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final fullKey = _cacheVersion + _cardPrefix + cardId;
      final timestampKey = _cacheVersion + _timestampPrefix + cardId;
      
      // Convertir a JSON y guardar
      final jsonData = json.encode(card.toJson());
      await prefs.setString(fullKey, jsonData);
      
      // Guardar timestamp
      await prefs.setString(timestampKey, DateTime.now().toIso8601String());
      
      log('Cached card: $cardId');
    } catch (e) {
      log('Error caching card: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      
      // Filtrar solo las claves relacionadas con nuestro caché
      final cacheKeys = keys.where((key) => 
        key.startsWith(_cacheVersion + _cardsPrefix) ||
        key.startsWith(_cacheVersion + _cardPrefix) ||
        key.startsWith(_cacheVersion + _timestampPrefix)
      ).toList();
      
      // Remover todas las claves del caché
      for (final key in cacheKeys) {
        await prefs.remove(key);
      }
      
      log('Cache cleared - removed ${cacheKeys.length} entries');
    } catch (e) {
      log('Error clearing cache: $e');
    }
  }

  @override
  Future<bool> hasCachedData(String cacheKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final fullKey = _cacheVersion + _cardsPrefix + _generateCacheKey(cacheKey);
      return prefs.containsKey(fullKey);
    } catch (e) {
      log('Error checking cache: $e');
      return false;
    }
  }

  @override
  Future<DateTime?> getCacheTimestamp(String cacheKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Primero intentar con la clave hasheada (usada para queries/páginas)
      final hashed = _generateCacheKey(cacheKey);
      final timestampKeyHashed = _cacheVersion + _timestampPrefix + hashed;
      final timestampStringHashed = prefs.getString(timestampKeyHashed);
      if (timestampStringHashed != null) {
        return DateTime.parse(timestampStringHashed);
      }

      // Si no existe, intentar con clave sin hash (usada para cartas individuales)
      final timestampKeyPlain = _cacheVersion + _timestampPrefix + cacheKey;
      final timestampStringPlain = prefs.getString(timestampKeyPlain);
      if (timestampStringPlain != null) {
        return DateTime.parse(timestampStringPlain);
      }

      return null;
    } catch (e) {
      log('Error getting cache timestamp: $e');
      return null;
    }
  }

  @override
  Future<PokemonCardsResponseModel?> getCardsFromLocalJson({
    required int page,
    int pageSize = 20,
    Set<String>? typeFilters,
  }) async {
    try {
      log('Loading cards from local JSON file - page: $page, filters: $typeFilters');
      
      // Cargar el archivo JSON
      final jsonString = await rootBundle.loadString('lib/pokemon_cards/data/datasources/pokemon_ia.json');
      final jsonData = json.decode(jsonString) as Map<String, dynamic>;
      
      // Obtener todas las cartas
      final allCards = (jsonData['data'] as List)
          .map((cardJson) => PokemonCardModel.fromJson(cardJson as Map<String, dynamic>))
          .toList();
      
      // Aplicar filtros de tipo si existen
      List<PokemonCardModel> filteredCards = allCards;
      if (typeFilters != null && typeFilters.isNotEmpty) {
        filteredCards = allCards.where((card) {
          return card.types?.any((cardType) => typeFilters.contains(cardType)) ?? false;
        }).toList();
      }
      
      // Calcular paginación
      final startIndex = (page - 1) * pageSize;
      final endIndex = startIndex + pageSize;
      
      if (startIndex >= filteredCards.length) {
        // Página fuera de rango
        return PokemonCardsResponseModel(
          data: [],
          page: page,
          pageSize: pageSize,
          count: 0,
          totalCount: filteredCards.length,
        );
      }
      
      // Obtener el subset de cartas para la página actual
      final pageCards = filteredCards.sublist(
        startIndex,
        endIndex > filteredCards.length ? filteredCards.length : endIndex,
      );
      
      log('Loaded ${pageCards.length} cards from JSON (page $page of ${(filteredCards.length / pageSize).ceil()})');
      
      return PokemonCardsResponseModel(
        data: pageCards,
        page: page,
        pageSize: pageSize,
        count: pageCards.length,
        totalCount: filteredCards.length,
      );
      
    } catch (e) {
      log('Error loading cards from local JSON: $e');
      return null;
    }
  }

  @override
  Future<PokemonCardModel?> getCardFromLocalJson(String cardId) async {
    try {
      log('Loading card $cardId from local JSON file');
      
      // Cargar el archivo JSON
      final jsonString = await rootBundle.loadString('lib/pokemon_cards/data/datasources/pokemon_ia.json');
      final jsonData = json.decode(jsonString) as Map<String, dynamic>;
      
      // Buscar la carta específica
      final cardsData = jsonData['data'] as List;
      final cardData = cardsData.firstWhere(
        (cardJson) => cardJson['id'] == cardId,
        orElse: () => null,
      );
      
      if (cardData != null) {
        log('Found card $cardId in local JSON');
        return PokemonCardModel.fromJson(cardData as Map<String, dynamic>);
      }
      
      log('Card $cardId not found in local JSON');
      return null;
      
    } catch (e) {
      log('Error loading card from local JSON: $e');
      return null;
    }
  }

  /// Genera una clave de caché única basada en los parámetros
  String _generateCacheKey(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString().substring(0, 16); // Usar solo los primeros 16 caracteres
  }
}