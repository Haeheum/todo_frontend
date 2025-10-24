import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

import '../model/login_request.dart';
import '../model/login_response.dart';
import '../model/user.dart';
import '../utils/result.dart';
import 'auth_api_client.dart';

typedef SignUpRequest = LoginRequest;
typedef SignUpResponse = LoginResponse;

class AuthRepository extends ChangeNotifier {
  AuthRepository({required AuthApiClient authApiClient})
    : _authApiClient = authApiClient;

  final AuthApiClient _authApiClient;

  User? _currentUser;

  bool get isLoggedIn => _currentUser != null;

  User? get currentUser => _currentUser;

  final _log = Logger('AuthRepository');

  Future<Result<User>> login({
    required String name,
    required String password,
  }) async {
    final result = await _authApiClient.login(
      LoginRequest(name: name, password: password),
    );
    switch (result) {
      case Ok<LoginResponse>():
        _currentUser = result.value.user;
        _log.info('User logged in: ${_currentUser!.name}');
        notifyListeners();
        return Result.ok(result.value.user);
      case Error<LoginResponse>():
        _log.warning('Error logging in: ${result.error}');
        return Result.error(result.error);
    }
  }

  Future<Result<void>> signUp({
    required String name,
    required String password,
  }) async {
    final result = await _authApiClient.signUp(
      SignUpRequest(name: name, password: password),
    );
    switch (result) {
      case Ok<SignUpResponse>():
        _log.info('User signed up successfully');
        return const Result.ok(null);
      case Error<SignUpResponse>():
        _log.warning('Error signing up: ${result.error}');
        return Result.error(result.error);
    }
  }

  void logout() {
    _currentUser = null;
    _log.info('User logged out');
    notifyListeners();
  }
}
