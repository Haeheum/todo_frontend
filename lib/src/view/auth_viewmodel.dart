import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

import '../data/auth_repository.dart';
import '../model/user.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({required AuthRepository authRepository})
    : _authRepository = authRepository {
    _authRepository.addListener(_onAuthRepositoryChange);
  }

  final _log = Logger('AuthViewModel');
  final AuthRepository _authRepository;

  bool get isLoggedIn => _authRepository.isLoggedIn;
  User? get user => _authRepository.currentUser;

  void _onAuthRepositoryChange() {
    notifyListeners();
    _log.info('Change notified in AuthViewModel.');
  }

  Future<void> login(String name, String password) async {
    await _authRepository.login(name: name, password: password);
  }

  Future<void> signup(String name, String password) async {
    await _authRepository.signUp(name: name, password: password);
  }

  Future<void> logout() async {
    _authRepository.logout();
  }

  @override
  void dispose() {
    _authRepository.removeListener(_onAuthRepositoryChange);
    super.dispose();
  }
}
