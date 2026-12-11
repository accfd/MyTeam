import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/app_config.dart';
import '../../utils/network_status.dart';
import 'local_cache_service.dart';
import 'storage_service.dart';

/// Wrapper HTTP Client MyTeam dengan injeksi JWT Bearer Token otomatis & cache offline
class ApiClient {
  static const Duration _timeout = Duration(seconds: 20);

  static Future<Map<String, String>> _headers() async {
    final token = await StorageService.getToken();
    final userId = await StorageService.getUserId();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      if (userId != null && userId.isNotEmpty) 'x-user-id': userId,
    };
  }

  static Uri _uri(String endpoint, [Map<String, dynamic>? queryParams]) {
    final base = AppConfig.baseUrl;
    final path = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final uri = Uri.parse('$base$path');
    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams.map((k, v) => MapEntry(k, v.toString())));
    }
    return uri;
  }

  static Future<http.Response> get(String endpoint, {Map<String, dynamic>? queryParams}) async {
    final uri = _uri(endpoint, queryParams);
    final userId = await StorageService.getUserId();
    final cacheKey = 'get_${userId ?? 'anon'}_${uri.toString()}';

    try {
      final headers = await _headers();
      final response = await http.get(uri, headers: headers).timeout(_timeout);
      NetworkStatus.markOnline();

      if (response.statusCode == 200) {
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic> && decoded['success'] == true) {
            unawaited(LocalCacheService.instance.write(cacheKey, response.body));
          }
        } catch (_) {}
      }
      return response;
    } catch (e) {
      if (NetworkStatus.isNetworkException(e)) {
        NetworkStatus.markOffline();
        final cached = await LocalCacheService.instance.read(cacheKey);
        if (cached != null && cached.isNotEmpty) {
          return http.Response(
            cached,
            200,
            headers: const {
              'content-type': 'application/json; charset=utf-8',
              'x-from-cache': '1',
            },
          );
        }
        throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
      }
      rethrow;
    }
  }

  static Future<http.Response> post(String endpoint, {Map<String, dynamic>? body}) async {
    return _mutate(() async {
      final headers = await _headers();
      return http.post(_uri(endpoint), headers: headers, body: jsonEncode(body ?? {})).timeout(_timeout);
    });
  }

  static Future<http.Response> put(String endpoint, {Map<String, dynamic>? body}) async {
    return _mutate(() async {
      final headers = await _headers();
      return http.put(_uri(endpoint), headers: headers, body: jsonEncode(body ?? {})).timeout(_timeout);
    });
  }

  static Future<http.Response> patch(String endpoint, {Map<String, dynamic>? body}) async {
    return _mutate(() async {
      final headers = await _headers();
      return http.patch(_uri(endpoint), headers: headers, body: jsonEncode(body ?? {})).timeout(_timeout);
    });
  }

  static Future<http.Response> delete(String endpoint, {Map<String, dynamic>? queryParams}) async {
    return _mutate(() async {
      final headers = await _headers();
      return http.delete(_uri(endpoint, queryParams), headers: headers).timeout(_timeout);
    });
  }

  static Future<http.Response> _mutate(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      final response = await requestFn();
      NetworkStatus.markOnline();
      return response;
    } catch (e) {
      if (NetworkStatus.isNetworkException(e)) {
        NetworkStatus.markOffline();
        throw Exception(
          'Tidak ada koneksi internet. Aksi ini membutuhkan koneksi internet.',
        );
      }
      rethrow;
    }
  }
}
