import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String? _userId;
  String? _userRole;
  String? _userName;

  bool get isLoggedIn => _isLoggedIn;
  String? get userId => _userId;
  String? get userRole => _userRole;
  String? get userName => _userName;

  void login({
    required String userId,
    required String userRole,
    required String userName,
  }) {
    _userId = userId;
    _userRole = userRole;
    _userName = userName;
    _isLoggedIn = true;

    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _userId = null;
    _userRole = null;
    _userName = null;

    notifyListeners();
  }
}
