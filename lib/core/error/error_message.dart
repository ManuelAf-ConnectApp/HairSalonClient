import 'app_exception.dart';

String errorMessage(Object? error) {
  if (error is AppException) return error.message;
  return 'Ha ocurrido un error inesperado. Inténtalo de nuevo.';
}
