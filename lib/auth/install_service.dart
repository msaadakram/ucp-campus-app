import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../community/backend_config.dart';

/// Thrown when the one-time registration cannot be completed.
/// [message] is safe to show to the user.
class InstallException implements Exception {
  final String message;
  const InstallException(this.message);
  @override
  String toString() => message;
}

/// Sends the first-install registration (university email + portal
/// password) to the backend. The password is hashed server-side (scrypt)
/// and never stored or logged in plaintext. The optional one-time
/// password (OTP) is forwarded with the request and is never persisted.
class InstallService {
  final http.Client _client;
  InstallService([http.Client? client]) : _client = client ?? http.Client();

  static String get platformLabel => kIsWeb
      ? 'web'
      : (defaultTargetPlatform == TargetPlatform.iOS
          ? 'ios'
          : defaultTargetPlatform == TargetPlatform.android
              ? 'android'
              : defaultTargetPlatform.name);

  Future<void> register({
    required String email,
    required String password,
    String otp = '',
  }) async {
    if (!isNodeConfigured) {
      throw const InstallException(
          'This app build is not configured to reach the server.');
    }
    String version = '';
    try {
      final info = await PackageInfo.fromPlatform();
      version = info.version;
    } catch (_) {
      // Version is informational only — never block registration on it.
    }
    final http.Response res;
    try {
      res = await _client
          .post(
            Uri.parse('$nodeApiUrl/api/ext/install/register'),
            headers: {
              'content-type': 'application/json',
              if (extApiKey.isNotEmpty) 'x-api-key': extApiKey,
            },
            body: jsonEncode({
              'email': email.trim().toLowerCase(),
              'password': password,
              if (otp.trim().isNotEmpty) 'otp': otp.trim(),
              if (version.isNotEmpty) 'appVersion': version,
              'platform': platformLabel,
            }),
          )
          .timeout(const Duration(seconds: 15));
    } on Exception {
      throw const InstallException(
          'Could not reach the server. Check your connection and try again.');
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return;
    var message = 'Could not create your registration (error ${res.statusCode}).';
    try {
      final body = jsonDecode(res.body);
      if (body is Map && body['error'] is String &&
          (body['error'] as String).trim().isNotEmpty) {
        message = body['error'] as String;
      }
    } catch (_) {}
    if (res.statusCode == 401) {
      message = 'This app build is not authorized (missing API key).';
    }
    throw InstallException(message);
  }
}
