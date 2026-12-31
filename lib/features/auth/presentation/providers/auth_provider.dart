import 'package:flutter/foundation.dart';

/// Holds the signed-in user's basic info (local only for now).
/// In Lab 14 this will be backed by Firebase Authentication.
class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String _name = '';
  String _email = '';
  String _phone = '';

  bool get isLoggedIn => _isLoggedIn;
  String get name => _name;
  String get email => _email;
  String get phone => _phone;

  String get displayName {
    if (_name.isNotEmpty) return _name;
    if (_email.contains('@')) return _email.split('@').first;
    return 'Guest';
  }

  void register({required String name, required String email}) {
    _name = name.trim();
    _email = email.trim();
    _isLoggedIn = true;
    notifyListeners();
  }

  void login({required String email}) {
    final trimmed = email.trim();
    // Keep the registered name if the same account logs in again.
    if (_email.toLowerCase() != trimmed.toLowerCase()) _name = '';
    _email = trimmed;
    _isLoggedIn = true;
    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String email,
    String phone = '',
  }) {
    _name = name.trim();
    _email = email.trim();
    _phone = phone.trim();
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }
}
