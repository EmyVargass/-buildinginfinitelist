import 'dart:developer';
import '../../domain/entities/pokemon_card.dart';
import '../../domain/repositories/pokemon_card_repository.dart';
import '../datasources/pokemon_card_remote_datasource.dart';
import '../datasources/pokemon_card_local_datasource.dart';

class PokemonCardRepositoryImpl implements PokemonCardRepository {
  PokemonCardRepositoryImpl({
    required PokemonCardRemoteDataSource remoteDataSource,
    required PokemonCardLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final PokemonCardRemoteDataSource _remoteDataSource;
  final PokemonCardLocalDataSource _localDataSource;
  
  // Duración del caché: 1 hora
  static const Duration _cacheDuration = Duration(hours: 1);

  @override
  Future<List<PokemonCard>> getCards({
    required int page,
    int pageSize = 20,
    Set<String>? typeFilters,
  }) async {
    // Crear clave única para esta consulta
    final cacheKey = _generateCacheKey(page, pageSize, typeFilters);
    
    try {
      // 1. Verificar si hay datos en caché y si son válidos
      final cachedResponse = await _localDataSource.getCachedCards(cacheKey);
      final cacheTimestamp = await _localDataSource.getCacheTimestamp(cacheKey);
      
      if (cachedResponse != null && cacheTimestamp != null) {
        final now = DateTime.now();
        final cacheAge = now.difference(cacheTimestamp);
        
        // Si el caché es válido (menos de 1 hora), usar datos del caché
        if (cacheAge < _cacheDuration) {
          log('Using cached data for key: $cacheKey');
          return cachedResponse.data.map((model) => model.toEntity()).toList();
        }
      }
      
      // 2. Si no hay caché válido, intentar obtener datos remotos
      log('Fetching fresh data from remote API');
      final remoteResponse = await _remoteDataSource.getCards(
        page: page,
        pageSize: pageSize,
        typeFilters: typeFilters,
      );
      
      // 3. Guardar los nuevos datos en caché
      await _localDataSource.cacheCards(cacheKey, remoteResponse);
      
      // 4. Convertir y retornar los datos
      return remoteResponse.data.map((model) => model.toEntity()).toList();
      
    } on DatasourceException catch (e) {
      log('Remote API error: ${e.message}');
      
      // Si falla la API remota, intentar usar datos del caché (sin importar la edad)
      final cachedResponse = await _localDataSource.getCachedCards(cacheKey);
      if (cachedResponse != null) {
        log('Using stale cached data due to network error');
        return cachedResponse.data.map((model) => model.toEntity()).toList();
      }
      
      // Como último recurso, usar el archivo JSON local
      final jsonResponse = await _localDataSource.getCardsFromLocalJson(
        page: page,
        pageSize: pageSize,
        typeFilters: typeFilters,
      );
      if (jsonResponse != null) {
        log('Using local JSON data as fallback');
        // También guardar en caché para futuras consultas
        await _localDataSource.cacheCards(cacheKey, jsonResponse);
        return jsonResponse.data.map((model) => model.toEntity()).toList();
      }
      
      // Si no hay caché ni JSON, propagar el error
      throw Exception('No se pudieron cargar las cartas: ${e.message}');
    } catch (e) {
      log('Unexpected error: $e');
      
      // Para cualquier otro error, intentar usar caché
      final cachedResponse = await _localDataSource.getCachedCards(cacheKey);
      if (cachedResponse != null) {
        log('Using cached data due to unexpected error');
        return cachedResponse.data.map((model) => model.toEntity()).toList();
      }
      
      // Como último recurso, usar el archivo JSON local
      final jsonResponse = await _localDataSource.getCardsFromLocalJson(
        page: page,
        pageSize: pageSize,
        typeFilters: typeFilters,
      );
      if (jsonResponse != null) {
        log('Using local JSON data as fallback after unexpected error');
        return jsonResponse.data.map((model) => model.toEntity()).toList();
      }
      
      throw Exception('Error inesperado al cargar las cartas: $e');
    }
  }

  @override
  Future<PokemonCard> getCardById(String cardId) async {
    try {
      // 1. Verificar si la carta está en caché
      final cachedCard = await _localDataSource.getCachedCard(cardId);
      final cacheTimestamp = await _localDataSource.getCacheTimestamp(cardId);
      
      if (cachedCard != null && cacheTimestamp != null) {
        final now = DateTime.now();
        final cacheAge = now.difference(cacheTimestamp);
        
        // Si el caché es válido, usar datos del caché
        if (cacheAge < _cacheDuration) {
          log('Using cached card: $cardId');
          return cachedCard.toEntity();
        }
      }
      
      // 2. Si no hay caché válido, obtener de la API remota
      log('Fetching card from remote API: $cardId');
      final remoteCard = await _remoteDataSource.getCardById(cardId);
      
      // 3. Guardar la carta en caché
      await _localDataSource.cacheCard(cardId, remoteCard);
      
      // 4. Retornar la carta
      return remoteCard.toEntity();
      
    } on DatasourceException catch (e) {
      log('Remote API error for card $cardId: ${e.message}');
      
      // Si falla la API remota, intentar usar datos del caché (sin importar la edad)
      final cachedCard = await _localDataSource.getCachedCard(cardId);
      if (cachedCard != null) {
        log('Using stale cached card due to network error: $cardId');
        return cachedCard.toEntity();
      }
      
      // Como último recurso, usar el archivo JSON local
      final jsonCard = await _localDataSource.getCardFromLocalJson(cardId);
      if (jsonCard != null) {
        log('Using local JSON data as fallback for card: $cardId');
        // También guardar en caché para futuras consultas
        await _localDataSource.cacheCard(cardId, jsonCard);
        return jsonCard.toEntity();
      }
      
      // Si no hay caché ni JSON, propagar el error
      throw Exception('No se pudo cargar la carta: ${e.message}');
    } catch (e) {
      log('Error fetching card $cardId: $e');
      
      // Intentar usar caché como fallback
      final cachedCard = await _localDataSource.getCachedCard(cardId);
      if (cachedCard != null) {
        log('Using cached card as fallback: $cardId');
        return cachedCard.toEntity();
      }
      
      // Como último recurso, usar el archivo JSON local
      final jsonCard = await _localDataSource.getCardFromLocalJson(cardId);
      if (jsonCard != null) {
        log('Using local JSON data as fallback for card after error: $cardId');
        return jsonCard.toEntity();
      }
      
      throw Exception('No se pudo cargar la carta: $e');
    }
  }

  /// Genera una clave única para el caché basada en los parámetros de consulta
  String _generateCacheKey(int page, int pageSize, Set<String>? typeFilters) {
    final filters = typeFilters?.toList();
    filters?.sort();
    return 'page_${page}_size_${pageSize}_filters_${filters?.join('_') ?? 'none'}';
  }
}