import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'config.dart';
import 'local_settings.dart';
import 'token_storage.dart';

/// An error with a message that is safe to show to the user.
class ApiException implements Exception {
  final String message;
  final int? statusCode; // null when the server gave no answer
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// The one class that talks to the backend. It adds the JWT header, turns
/// errors into friendly messages and logs the user out on a 401.
class ApiClient {
  ApiClient({
    http.Client? httpClient,
    TokenStorage? storage,
    LocalSettings? settings,
  }) : _http = httpClient ?? http.Client(),
       _storage = storage ?? TokenStorage(),
       settings = settings ?? LocalSettings();

  final http.Client _http;
  final TokenStorage _storage;
  String? _token;

  /// Choices kept on this device (every screen already has the ApiClient).
  final LocalSettings settings;

  bool get isLoggedIn => _token != null;

  /// Set in main.dart: opens the Login screen, with an optional message.
  void Function(String? message)? onLoggedOut;

  /// Goes up by 1 after every successful change (add, edit, delete).
  /// Screens listen to it so they reload when data changes.
  final ValueNotifier<int> dataVersion = ValueNotifier(0);

  // ---------- Login state ----------

  /// Load a saved token when the app starts.
  Future<void> loadToken() async {
    try {
      _token = await _storage.read();
    } catch (_) {
      _token = null; // storage can't be read: the user just logs in again
    }
  }

  /// With [remember] off ("Keep me signed in"), the token is only kept in
  /// memory, so closing the app logs the user out.
  Future<void> saveToken(String token, {bool remember = true}) async {
    _token = token;
    if (remember) {
      await _storage.save(token);
    } else {
      await _storage.clear();
    }
  }

  Future<void> logout({String? message}) async {
    _token = null;
    try {
      await _storage.clear();
    } finally {
      onLoggedOut?.call(message);
    }
  }

  // ---------- Requests ----------

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      send('GET', path, query: query);
  Future<dynamic> post(String path, [Map<String, dynamic>? body]) =>
      send('POST', path, body: body);
  Future<dynamic> put(String path, Map<String, dynamic> body) =>
      send('PUT', path, body: body);
  Future<dynamic> delete(String path) => send('DELETE', path);

  /// Send one request and return the decoded JSON (null when there is no body).
  /// Throws an [ApiException] if anything goes wrong.
  Future<dynamic> send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final sentToken = _token; // remember which token this request used
    final request = http.Request(
      method,
      Uri.parse('$apiBaseUrl$path').replace(queryParameters: query),
    );
    if (sentToken != null) {
      request.headers['Authorization'] = 'Bearer $sentToken';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _http
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw ApiException('The server took too long to answer. Try again.');
    } on http.ClientException {
      throw ApiException(
        "Can't reach the server. Check your internet connection.",
      );
    }

    final data = _decode(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (method != 'GET' && sentToken != null) dataVersion.value++;
      return data;
    }

    // 401 with a token = the login expired. (A 401 without a token is just a
    // wrong password on the login screen, handled as a normal error below.)
    if (response.statusCode == 401 && sentToken != null) {
      const message = 'Your session has expired. Please log in again.';
      // Several requests can fail together; only the first one logs out.
      if (sentToken == _token) await logout(message: message);
      throw ApiException(message);
    }
    throw ApiException(
      errorMessage(response.statusCode, data),
      statusCode: response.statusCode,
    );
  }

  dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      return null; // for example a plain text "Internal Server Error"
    }
  }
}

/// Turn a FastAPI error into one readable message.
///   400/401/404: {"detail": "Email already registered"}
///   422:         {"detail": [{"loc": ["body", "email"], "msg": "..."}]}
String errorMessage(int statusCode, dynamic data) {
  final detail = data is Map ? data['detail'] : null;
  if (detail is String) return detail;
  if (detail is List && detail.isNotEmpty) {
    return detail
        .map((error) {
          final field = (error['loc'] as List).last.toString();
          final message = error['msg'].toString().replaceFirst(
            'Value error, ',
            '',
          );
          if (field == 'body') return message; // about the whole form
          final label = field.replaceAll('_', ' ');
          return '${label[0].toUpperCase()}${label.substring(1)}: $message';
        })
        .join('\n');
  }
  if (statusCode >= 500) return 'The server had a problem. Try again later.';
  return 'Something went wrong. Please try again.';
}
