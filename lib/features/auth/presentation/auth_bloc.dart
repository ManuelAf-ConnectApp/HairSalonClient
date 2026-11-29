import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/auth_failure.dart';
import '../domain/auth_repository.dart';

sealed class AuthState {
  const AuthState();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSubmitting extends AuthState {
  const AuthSubmitting();
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

class Authenticated extends AuthState {
  const Authenticated();
}

class AuthError extends AuthState {
  const AuthError(this.message);
  final String message;
}

class AuthRestoreFailure extends AuthState {
  const AuthRestoreFailure(this.message);
  final String message;
}

class AuthBloc extends Cubit<AuthState> {
  AuthBloc(this._repository, {this.onSessionEnded})
      : super(const AuthLoading());
  final void Function()? onSessionEnded;
  final AuthRepository _repository;
  Future<void> restore() async {
    try {
      emit(await _repository.hasSession()
          ? const Authenticated()
          : const Unauthenticated());
    } catch (_) {
      emit(const AuthRestoreFailure('No se ha podido iniciar la aplicación.'));
    }
  }

  Future<void> signIn(String email, String password) async {
    emit(const AuthSubmitting());
    try {
      await _repository.signIn(email, password);
      emit(const Authenticated());
    } on AuthFailure catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(const AuthError(
          'No se ha podido iniciar sesión. Inténtalo de nuevo.'));
    }
  }

  Future<void> signUp(
      {required String firstName,
      required String lastName,
      required String city,
      required String email,
      required String password}) async {
    emit(const AuthSubmitting());
    try {
      await _repository.signUp(
          firstName: firstName,
          lastName: lastName,
          city: city,
          email: email,
          password: password);
      emit(const Authenticated());
    } on AuthFailure catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(const AuthError(
          'No se ha podido crear la cuenta. Inténtalo de nuevo.'));
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    onSessionEnded?.call();
    emit(const Unauthenticated());
  }

  Future<void> deleteAccount() async {
    emit(const AuthSubmitting());
    try {
      await _repository.deleteAccount();
      onSessionEnded?.call();
      emit(const Unauthenticated());
    } on AuthFailure catch (error) {
      emit(AuthError(error.message));
    } catch (_) {
      emit(const AuthError('No se ha podido borrar la cuenta demo.'));
    }
  }
}
