import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/app_config.dart';
import '../../utils/app_logger.dart';
import '../../utils/network_status.dart';
import '../../utils/result.dart';
import 'local_cache_service.dart';
import 'local_storage_service.dart';

/// Persistent HTTP Client terpusat dengan injeksi JWT + validasi status HTTP -> `Result<T>`.
class DataApiClient {
  DataApiClient({
    required LocalStorageService storageService,
    http.Client? client,
  })  : _storageService = storageService,
        _client = client ?? http.Client();

  final LocalStorageService _storageService;
  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 20);

  Future<Map<String, String>> _headers() async {
    final token = await _storageService.getToken();
    final userId = await _storageService.getUserId();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      if (userId != null && userId.isNotEmpty) 'x-user-id': userId,
    };
  }

  Uri buildUri(String endpoint, [Map<String, dynamic>? queryParams]) {
    final base = AppConfig.baseUrl;
    final path = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final uri = Uri.parse('$base$path');
    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(
        queryParameters: queryParams.map((k, v) => MapEntry(k, v.toString())),
      );
    }
    return uri;
  }

  Future<Map<String, String>> authHeaders() async {
    final token = await _storageService.getToken();
    final userId = await _storageService.getUserId();
    return {
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      if (userId != null && userId.isNotEmpty) 'x-user-id': userId,
    };
  }

  Future<String?> getUserId() => _storageService.getUserId();

  Future<Result<Map<String, dynamic>>> get(
    String endpoint, {
    Map<String, dynamic>? queryParams,
  }) async {
    final uri = buildUri(endpoint, queryParams);
    final userId = await _storageService.getUserId();
    final cacheKey = 'get_${userId ?? 'anon'}_${uri.toString()}';

    return _send(
      () async {
        final headers = await _headers();
        return _client.get(uri, headers: headers).timeout(_timeout);
      },
      'GET $endpoint',
      cacheKey: cacheKey,
    );
  }

  Future<Result<Map<String, dynamic>>> post(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    return _send(() async {
      final headers = await _headers();
      return _client
          .post(
            buildUri(endpoint),
            headers: headers,
            body: jsonEncode(body ?? {}),
          )
          .timeout(_timeout);
    }, 'POST $endpoint');
  }

  Future<Result<Map<String, dynamic>>> put(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    return _send(() async {
      final headers = await _headers();
      return _client
          .put(
            buildUri(endpoint),
            headers: headers,
            body: jsonEncode(body ?? {}),
          )
          .timeout(_timeout);
    }, 'PUT $endpoint');
  }

  Future<Result<Map<String, dynamic>>> patch(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    return _send(() async {
      final headers = await _headers();
      return _client
          .patch(
            buildUri(endpoint),
            headers: headers,
            body: jsonEncode(body ?? {}),
          )
          .timeout(_timeout);
    }, 'PATCH $endpoint');
  }

  Future<Result<Map<String, dynamic>>> delete(
    String endpoint, {
    Map<String, dynamic>? queryParams,
  }) async {
    return _send(() async {
      final headers = await _headers();
      return _client
          .delete(buildUri(endpoint, queryParams), headers: headers)
          .timeout(_timeout);
    }, 'DELETE $endpoint');
  }

  Future<Result<Map<String, dynamic>>> _send(
    Future<http.Response> Function() requestFn,
    String label, {
    String? cacheKey,
  }) async {
    try {
      final response = await requestFn();
      NetworkStatus.markOnline();
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return Result.error(
          Exception('Format respon server tidak valid ($label).'),
        );
      }
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          decoded['success'] == true) {
        if (cacheKey != null) {
          unawaited(LocalCacheService.instance.write(cacheKey, response.body));
        }
        return Result.ok(decoded);
      }
      final msg = decoded['message']?.toString() ??
          'Permintaan gagal (HTTP ${response.statusCode}).';
      return Result.error(Exception(msg));
    } catch (e, st) {
      if (NetworkStatus.isNetworkException(e)) {
        NetworkStatus.markOffline();
        if (cacheKey != null) {
          final cachedRaw = await LocalCacheService.instance.read(cacheKey);
          if (cachedRaw != null && cachedRaw.isNotEmpty) {
            try {
              final cachedDecoded = jsonDecode(cachedRaw);
              if (cachedDecoded is Map<String, dynamic>) {
                AppLogger.log(
                  'Offline fallback cache digunakan untuk $label',
                  module: 'network',
                );
                return Result.ok(cachedDecoded);
              }
            } catch (_) {}
          }
          return Result.error(
            Exception('Tidak ada koneksi internet. Periksa jaringan Anda.'),
          );
        }
        return Result.error(
          Exception(
            'Tidak ada koneksi internet. Aksi ini membutuhkan koneksi internet.',
          ),
        );
      }
      AppLogger.log('HTTP error pada $label', module: 'network', error: e, stackTrace: st);
      return Result.error(e is Exception ? e : Exception(e.toString()));
    }
  }

  void dispose() => _client.close();
}
