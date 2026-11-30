import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/models/project.dart';

/// Pengecualian khusus untuk menandai kegagalan komunikasi HTTP dengan API backend.
class ApiException implements Exception {
  /// Membuat instance [ApiException] dengan [statusCode] dan pesan [message].
  const ApiException({required this.statusCode, required this.message});

  /// Kode status HTTP yang dikembalikan oleh server.
  final int statusCode;

  /// Pesan kesalahan yang telah diekstrak dari respons server.
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Representasi respons autentikasi token dari endpoint `/api/v1/auth/`.
class AuthResponse {
  /// Membuat instance [AuthResponse].
  const AuthResponse({
    required this.token,
    required this.username,
    this.isSuperuser = false,
    this.isEditor = false,
  });

  /// Token DRF yang digunakan pada header `Authorization: Token <key>`.
  final String token;

  /// Username pengguna yang terautentikasi.
  final String username;

  /// Apakah pengguna adalah pemilik portofolio (superuser).
  final bool isSuperuser;

  /// Apakah pengguna termasuk grup Editor.
  final bool isEditor;
}

/// Klien HTTP terpusat untuk berkomunikasi dengan REST API Django (DRF).
class ApiClient {
  /// Membuat instance [ApiClient].
  /// [httpClient] dapat disuntikkan untuk keperluan pengujian unit (MockClient).
  ApiClient({http.Client? httpClient, String? baseUrl})
    : _httpClient = httpClient ?? http.Client(),
      baseUrl =
          baseUrl ??
          const String.fromEnvironment(
            'API_BASE_URL',
            defaultValue: 'https://adinda-madya-myportofolio.pws.cs.ui.ac.id',
          );

  final http.Client _httpClient;

  /// URL dasar server backend Django.
  final String baseUrl;

  Map<String, String> _headers({String? token}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Token $token';
    }
    return headers;
  }

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final parsed = Uri.parse('$cleanBase$cleanPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return parsed;
    }
    return parsed.replace(queryParameters: queryParameters);
  }

  ApiException _buildException(http.Response response) {
    String message = 'Terjadi kesalahan (HTTP ${response.statusCode}).';
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        if (decoded['detail'] is String) {
          message = decoded['detail'] as String;
        } else {
          final messages = <String>[];
          decoded.forEach((key, value) {
            if (value is List) {
              messages.add('$key: ${value.join(', ')}');
            } else if (value is String) {
              messages.add('$key: $value');
            }
          });
          if (messages.isNotEmpty) {
            message = messages.join('\n');
          }
        }
      }
    } catch (_) {
      if (response.body.isNotEmpty && response.body.length < 200) {
        message = response.body;
      }
    }
    return ApiException(statusCode: response.statusCode, message: message);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _buildException(response);
    }
  }

  /// Login dengan username dan password untuk memperoleh DRF Token.
  Future<AuthResponse> login({
    required String username,
    required String password,
  }) async {
    final response = await _httpClient.post(
      _uri('/api/v1/auth/login/'),
      headers: _headers(),
      body: jsonEncode({'username': username, 'password': password}),
    );
    _ensureSuccess(response);
    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return AuthResponse(
      token: data['token'] as String,
      username: data['username'] as String? ?? username,
      isSuperuser: data['is_superuser'] as bool? ?? false,
      isEditor: data['is_editor'] as bool? ?? false,
    );
  }

  /// Registrasi akun baru dan langsung memperoleh DRF Token.
  Future<AuthResponse> register({
    required String username,
    required String password,
  }) async {
    final response = await _httpClient.post(
      _uri('/api/v1/auth/register/'),
      headers: _headers(),
      body: jsonEncode({'username': username, 'password': password}),
    );
    _ensureSuccess(response);
    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return AuthResponse(
      token: data['token'] as String,
      username: data['username'] as String? ?? username,
      isSuperuser: data['is_superuser'] as bool? ?? false,
      isEditor: data['is_editor'] as bool? ?? false,
    );
  }

  /// Logout dari server dengan menghapus token pengguna.
  Future<void> logout({required String token}) async {
    final response = await _httpClient.post(
      _uri('/api/v1/auth/logout/'),
      headers: _headers(token: token),
    );
    if (response.statusCode != 401) {
      _ensureSuccess(response);
    }
  }

  /// Mengambil daftar riwayat edukasi (bersifat publik / read-only).
  Future<List<Education>> fetchEducations({
    String? token,
    String? schoolQuery,
  }) async {
    final query = (schoolQuery != null && schoolQuery.trim().isNotEmpty)
        ? {'school': schoolQuery.trim()}
        : null;
    final response = await _httpClient.get(
      _uri('/api/v1/educations/', query),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);
    final List<dynamic> list =
        jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    return list
        .map((item) => Education.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Menambahkan entri edukasi baru (memerlukan Token superuser).
  Future<Education> createEducation({
    required Education education,
    required String token,
  }) async {
    final response = await _httpClient.post(
      _uri('/api/v1/educations/'),
      headers: _headers(token: token),
      body: jsonEncode(education.toJson()),
    );
    _ensureSuccess(response);
    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return Education.fromJson(data);
  }

  /// Memperbarui entri edukasi via PATCH (memerlukan Token owner atau Editor).
  Future<Education> updateEducation({
    required int id,
    required Map<String, dynamic> data,
    required String token,
  }) async {
    final response = await _httpClient.patch(
      _uri('/api/v1/educations/$id/'),
      headers: _headers(token: token),
      body: jsonEncode(data),
    );
    _ensureSuccess(response);
    final decoded =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return Education.fromJson(decoded);
  }

  /// Menghapus entri edukasi via DELETE (memerlukan Token superuser).
  Future<void> deleteEducation({required int id, required String token}) async {
    final response = await _httpClient.delete(
      _uri('/api/v1/educations/$id/'),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);
  }

  /// Memberikan atau membatalkan star pada entri edukasi (memerlukan Token login).
  Future<Education> toggleEducationStar({
    required int id,
    required String token,
  }) async {
    final response = await _httpClient.post(
      _uri('/api/v1/educations/$id/star/'),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);
    final decoded =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return Education.fromJson(decoded);
  }

  /// Mengambil daftar proyek portofolio (bersifat publik).
  Future<List<Project>> fetchProjects({String? token}) async {
    final response = await _httpClient.get(
      _uri('/api/v1/projects/'),
      headers: _headers(token: token),
    );
    _ensureSuccess(response);
    final List<dynamic> list =
        jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    return list
        .map((item) => Project.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Menambahkan proyek baru (memerlukan Token superuser).
  Future<Project> createProject({
    required Project project,
    required String token,
  }) async {
    final response = await _httpClient.post(
      _uri('/api/v1/projects/'),
      headers: _headers(token: token),
      body: jsonEncode(project.toJson()),
    );
    _ensureSuccess(response);
    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return Project.fromJson(data);
  }
}
