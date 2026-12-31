/// Simple reusable form validators (return null when the value is valid).
abstract final class Validators {
  static final _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  static String? required(String? value, String label) =>
      (value == null || value.trim().isEmpty) ? '$label is required' : null;

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Full name is required';
    if (text.length < 3) return 'Name must be at least 3 characters';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email address is required';
    if (!_emailRegex.hasMatch(text)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Password is required';
    if (text.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }

  /// Optional phone number: digits only, 10-13 characters when provided.
  static String? optionalPhone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!RegExp(r'^\+?\d{10,13}$').hasMatch(text)) {
      return 'Enter a valid phone number (10-13 digits)';
    }
    return null;
  }

  static String? medicineName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Medicine name is required';
    if (text.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  static String? dosage(String? value) => required(value, 'Dosage');

  static String? stock(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Stock quantity is required';
    final number = int.tryParse(text);
    if (number == null) return 'Enter a whole number';
    if (number < 0 || number > 999) return 'Enter a number between 0 and 999';
    return null;
  }
}
