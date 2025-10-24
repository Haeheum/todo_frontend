import 'dart:convert';
import 'package:http/http.dart' as http;

import '../model/login_request.dart';
import '../model/login_response.dart';
import '../utils/result.dart';

typedef SignUpRequest = LoginRequest;
typedef SignUpResponse = LoginResponse;

class AuthApiClient {
  AuthApiClient({String? host, int? port, http.Client? client})
    : _baseUrl = 'http://${host ?? 'localhost'}:${port ?? 8080}',
      _client = client ?? http.Client();

  final String _baseUrl;
  final http.Client _client;

  final _headers = const {'Content-Type': 'application/json'};

  Future<Result<LoginResponse>> login(LoginRequest loginRequest) async {
    try {
      final uri = Uri.parse('$_baseUrl/login');
      final response = await _client.post(
        uri,
        headers: _headers,
        body: jsonEncode(loginRequest.toJson()),
      );

      if (response.statusCode == 200) {
        return Result.ok(
          LoginResponse.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>,
          ),
        );
      } else {
        return Result.error(
          Exception(
            'Login error: Status ${response.statusCode}, ${response.body}',
          ),
        );
      }
    } on Exception catch (error) {
      return Result.error(error);
    }
  }

  Future<Result<SignUpResponse>> signUp(SignUpRequest signUpRequest) async {
    try {
      final uri = Uri.parse('$_baseUrl/signup');
      final response = await _client.post(
        uri,
        headers: _headers,
        body: jsonEncode(signUpRequest.toJson()),
      );

      if (response.statusCode == 201) {
        return Result.ok(
          SignUpResponse.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>,
          ),
        );
      } else {
        return Result.error(
          Exception(
            'Signup error: Status ${response.statusCode}, ${response.body}',
          ),
        );
      }
    } on Exception catch (error) {
      return Result.error(error);
    }
  }
}
