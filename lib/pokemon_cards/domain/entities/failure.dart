import 'package:equatable/equatable.dart';

/// Clase base abstracta para representar fallos en la capa de dominio
abstract class Failure extends Equatable {
  const Failure([this.properties = const <dynamic>[]]);

  final List<dynamic> properties;

  @override
  List<Object?> get props => properties;
}

/// Fallo que ocurre cuando hay problemas de conectividad
class NetworkFailure extends Failure {
  const NetworkFailure() : super();

  @override
  String toString() => 'NetworkFailure: No hay conexión a internet';
}

/// Fallo que ocurre cuando el servidor responde con un error
class ServerFailure extends Failure {
  const ServerFailure([this.message = '']) : super();

  final String message;

  @override
  String toString() => 'ServerFailure: $message';
}

/// Fallo que ocurre cuando hay problemas con el cache local
class CacheFailure extends Failure {
  const CacheFailure() : super();

  @override
  String toString() => 'CacheFailure: Error accediendo al cache local';
}

/// Fallo que ocurre cuando no se encuentra el recurso solicitado
class NotFoundFailure extends Failure {
  const NotFoundFailure([this.resource = '']) : super();

  final String resource;

  @override
  String toString() => 'NotFoundFailure: $resource no fue encontrado';
}

/// Fallo que ocurre cuando los parámetros de entrada son inválidos
class InvalidInputFailure extends Failure {
  const InvalidInputFailure([this.message = '']) : super();

  final String message;

  @override
  String toString() => 'InvalidInputFailure: $message';
}