import 'package:dio/dio.dart';
import 'pokemon_cards/data/data.dart';
import 'pokemon_cards/domain/repositories/pokemon_card_repository.dart';

/// Configuración global de dependencias para la aplicación
class DependencyInjection {
  static late final PokemonCardRepository pokemonCardRepository;
  static late final PokemonCardRemoteDataSource remoteDataSource;
  static late final PokemonCardLocalDataSource localDataSource;

  /// Inicializa todas las dependencias de la aplicación
  static Future<void> initialize() async {
    // Configurar Dio para las llamadas HTTP
    final dio = Dio();
    dio.options = BaseOptions(
      baseUrl: 'https://api.pokemontcg.io/v2/',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    // Inicializar datasources
    remoteDataSource = PokemonCardRemoteDataSourceImpl(dio: dio);
    localDataSource = PokemonCardLocalDataSourceImpl();

    // Inicializar repositorio con ambos datasources
    pokemonCardRepository = PokemonCardRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
    );
  }

  /// Limpia todo el caché almacenado
  static Future<void> clearCache() async {
    await localDataSource.clearCache();
  }
}