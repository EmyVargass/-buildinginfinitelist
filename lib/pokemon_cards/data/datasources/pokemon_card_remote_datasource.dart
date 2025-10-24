import 'package:dio/dio.dart';
import '../models/models.dart';

/// Excepción personalizada para errores del datasource
class DatasourceException implements Exception {
  const DatasourceException(this.message);
  final String message;
  
  @override
  String toString() => 'DatasourceException: $message';
}

/// Contrato abstracto para el datasource de cartas Pokémon
abstract class PokemonCardRemoteDataSource {
  /// Obtiene cartas desde la API remota
  Future<PokemonCardsResponseModel> getCards({
    required int page, 
    int pageSize = 20,
    Set<String>? typeFilters,
  });
  
  /// Obtiene una carta específica por su ID
  Future<PokemonCardModel> getCardById(String cardId);
}

/// Implementación concreta del datasource remoto usando la API de Pokémon TCG
class PokemonCardRemoteDataSourceImpl implements PokemonCardRemoteDataSource {
  PokemonCardRemoteDataSourceImpl({Dio? dio}) : _dio = dio ?? Dio() {
    // Configuración base del cliente HTTP
    _dio.options = BaseOptions(
      baseUrl: 'https://api.pokemontcg.io/v2/',
      connectTimeout: const Duration(seconds: 15), // 15 segundos por intento
      receiveTimeout: const Duration(seconds: 15), // 15 segundos por intento
      sendTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  final Dio _dio;

  @override
  Future<PokemonCardsResponseModel> getCards({
    required int page,
    int pageSize = 20,
    Set<String>? typeFilters,
  }) async {
    const maxRetries = 2; // Solo 2 intentos
    const retryDelay = Duration(seconds: 1); // Reducido delay entre intentos
    
    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        print('🔄 Fetching cards from API - Page: $page, PageSize: $pageSize (Attempt $attempt/$maxRetries)');
        
        // Construir query parameters
        final queryParams = <String, dynamic>{
          'page': page,
          'pageSize': pageSize,
        };
        
        // Agregar filtros por tipo si existen
        if (typeFilters != null && typeFilters.isNotEmpty) {
          // La API de Pokémon TCG usa 'q' para queries de búsqueda
          // Para múltiples tipos: types:"Fire" OR types:"Water"
          final typeQuery = typeFilters.map((type) => 'types:"$type"').join(' OR ');
          queryParams['q'] = typeQuery;
          print('🔍 Applying type filters: $typeQuery');
        }
        
        final response = await _dio.get(
          'cards',
          queryParameters: queryParams,
        );

        print('📡 API Response Status: ${response.statusCode}');
        
        if (response.statusCode == 200) {
          print('✅ API call successful, parsing response...');
          final result = PokemonCardsResponseModel.fromJson(response.data);
          print('✅ Parsed ${result.data.length} cards successfully');
          return result;
        } else {
          print('❌ API Error: Status ${response.statusCode}');
          throw DatasourceException(
            'Error del servidor: ${response.statusCode}',
          );
        }
      } on DioException catch (e) {
        print('❌ DioException occurred: ${e.type} (Attempt $attempt/$maxRetries)');
        print('❌ Error message: ${e.message}');
        
        // Si es el último intento, lanzar la excepción
        if (attempt == maxRetries) {
          switch (e.type) {
            case DioExceptionType.connectionTimeout:
            case DioExceptionType.sendTimeout:
            case DioExceptionType.receiveTimeout:
              throw const DatasourceException(
                'Tiempo de espera agotado después de varios intentos. Verifica tu conexión a internet.',
              );
            case DioExceptionType.badResponse:
              throw DatasourceException(
                'Error del servidor: ${e.response?.statusCode}',
              );
            case DioExceptionType.cancel:
              throw const DatasourceException('Solicitud cancelada');
            case DioExceptionType.connectionError:
              throw const DatasourceException(
                'Error de conexión. Verifica tu conexión a internet.',
              );
            case DioExceptionType.badCertificate:
              throw const DatasourceException('Error de certificado SSL');
            case DioExceptionType.unknown:
              throw DatasourceException(
                'Error desconocido: ${e.message}',
              );
          }
        } else {
          // Si no es el último intento, esperar antes del siguiente
          print('⏳ Esperando ${retryDelay.inSeconds} segundos antes del siguiente intento...');
          await Future.delayed(retryDelay);
        }
      } catch (e) {
        print('❌ Unexpected error: $e (Attempt $attempt/$maxRetries)');
        if (attempt == maxRetries) {
          throw DatasourceException('Error inesperado: $e');
        } else {
          await Future.delayed(retryDelay);
        }
      }
    }
    
    // Este punto nunca debería alcanzarse, pero por seguridad
    throw const DatasourceException('Falló todos los intentos de conexión');
  }

  @override
  Future<PokemonCardModel> getCardById(String cardId) async {
    const maxRetries = 2; // Solo 2 intentos
    const retryDelay = Duration(seconds: 1); // Reducido delay entre intentos
    
    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        print('🔄 Fetching card by ID from API - CardID: $cardId (Attempt $attempt/$maxRetries)');
        
        final response = await _dio.get('cards/$cardId');

        print('📡 API Response Status: ${response.statusCode}');
        
        if (response.statusCode == 200) {
          print('✅ Card API call successful, parsing response...');
          final cardData = response.data['data'] as Map<String, dynamic>;
          final result = PokemonCardModel.fromJson(cardData);
          print('✅ Parsed card successfully: ${result.name}');
          return result;
        } else {
          print('❌ Card API Error: Status ${response.statusCode}');
          throw DatasourceException(
            'Error del servidor: ${response.statusCode}',
          );
        }
      } on DioException catch (e) {
        print('❌ DioException occurred for card $cardId: ${e.type} (Attempt $attempt/$maxRetries)');
        print('❌ Error message: ${e.message}');
        
        // Si es el último intento, lanzar la excepción
        if (attempt == maxRetries) {
          switch (e.type) {
            case DioExceptionType.connectionTimeout:
            case DioExceptionType.sendTimeout:
            case DioExceptionType.receiveTimeout:
              throw const DatasourceException(
                'Tiempo de espera agotado después de varios intentos. Verifica tu conexión a internet.',
              );
            case DioExceptionType.badResponse:
              throw DatasourceException(
                'Error del servidor: ${e.response?.statusCode}',
              );
            case DioExceptionType.cancel:
              throw const DatasourceException('Solicitud cancelada');
            case DioExceptionType.connectionError:
              throw const DatasourceException(
                'Error de conexión. Verifica tu conexión a internet.',
              );
            case DioExceptionType.badCertificate:
              throw const DatasourceException('Error de certificado SSL');
            case DioExceptionType.unknown:
              throw DatasourceException(
                'Error desconocido: ${e.message}',
              );
          }
        } else {
          // Si no es el último intento, esperar antes del siguiente
          print('⏳ Esperando ${retryDelay.inSeconds} segundos antes del siguiente intento...');
          await Future.delayed(retryDelay);
        }
      } catch (e) {
        print('❌ Unexpected error for card $cardId: $e (Attempt $attempt/$maxRetries)');
        if (attempt == maxRetries) {
          throw DatasourceException('Error inesperado: $e');
        } else {
          await Future.delayed(retryDelay);
        }
      }
    }
    
    // Este punto nunca debería alcanzarse, pero por seguridad
    throw const DatasourceException('Falló todos los intentos de conexión para obtener la carta');
  }
}