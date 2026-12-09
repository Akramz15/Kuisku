class Validators {
  Validators._();

  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nama lengkap wajib diisi';
    }
    if (trimmed.length < 2) {
      return 'Nama minimal 2 karakter';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email wajib diisi';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'Kata sandi wajib diisi';
    }
    if (text.length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) {
      return 'Konfirmasi kata sandi wajib diisi';
    }
    if (value != original) {
      return 'Konfirmasi kata sandi tidak cocok';
    }
    return null;
  }

  static String? validateRequired(
    String? value, {
    required String fieldName,
    int minLength = 1,
    int? maxLength,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$fieldName wajib diisi';
    }
    if (trimmed.length < minLength) {
      return '$fieldName minimal $minLength karakter';
    }
    if (maxLength != null && trimmed.length > maxLength) {
      return '$fieldName maksimal $maxLength karakter';
    }
    return null;
  }
}
