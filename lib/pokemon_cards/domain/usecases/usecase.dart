import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../entities/entities.dart';

/// Clase base abstracta para todos los casos de uso
/// 
/// Los casos de uso encapsulan la lógica de negocio específica y coordinan
/// el flujo de datos entre las entidades y los repositorios.
abstract class UseCase<T, Params> {
  /// Ejecuta el caso de uso con los parámetros proporcionados
  Future<Either<Failure, T>> call(Params params);
}

/// Clase que representa la ausencia de parámetros
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object> get props => [];
}