sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'No se ha podido conectar.']);
}

class RequestTimeoutException extends AppException {
  const RequestTimeoutException(
      [super.message = 'La solicitud ha tardado demasiado.']);
}

class ServerException extends AppException {
  const ServerException([super.message = 'El servicio no está disponible.']);
}
