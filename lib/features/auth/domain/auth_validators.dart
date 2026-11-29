abstract final class AuthValidators {
  static String normalizeEmail(String value) => value.trim().toLowerCase();

  static String? email(String? value) {
    final normalized = normalizeEmail(value ?? '');
    final atIndex = normalized.indexOf('@');
    if (atIndex <= 0 ||
        atIndex != normalized.lastIndexOf('@') ||
        atIndex == normalized.length - 1 ||
        !normalized.substring(atIndex + 1).contains('.')) {
      return 'Introduce un email válido.';
    }
    return null;
  }

  static String? requiredName(String? value) =>
      (value ?? '').trim().length < 3 ? 'Mínimo 3 caracteres.' : null;

  static String? password(String? value) =>
      (value ?? '').length < 8 ? 'Mínimo 8 caracteres.' : null;

  static String? matchingPassword(String? value, String password) =>
      value != password ? 'Las contraseñas no coinciden.' : null;
}
