import 'package:dio/dio.dart';

import '../../core/errors.dart';

class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.httpStatus,
    required this.retryable,
    this.traceId,
    this.details,
  });

  final String code;
  final int httpStatus;
  final bool retryable;
  final String? traceId;
  final Map<String, Object?>? details;

  DomainException toDomain() => DomainException(code, code, details: details);
}

abstract class TokenStore {
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> saveTokens(String accessToken, String refreshToken);
  Future<void> clearTokens();
}

class HisabiApiClient {
  HisabiApiClient({
    required String baseUrl,
    required int timeoutMs,
    required this.tokenStore,
    Dio? dioOverride,
  }) : _dio = dioOverride ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: Duration(milliseconds: timeoutMs),
                receiveTimeout: Duration(milliseconds: timeoutMs),
                sendTimeout: Duration(milliseconds: timeoutMs),
                headers: const {'Content-Type': 'application/json'},
              ),
            );

  final Dio _dio;
  final TokenStore tokenStore;
  Future<bool>? _refreshFuture;

  Future<Map<String, dynamic>> registerOwner({
    required String phone,
    required String password,
    required String deviceId,
    String? deviceLabel,
  }) async {
    final data = await _call(() => _dio.post('/auth/register', data: {
          'phone': phone,
          'password': password,
          'deviceId': deviceId,
          if (deviceLabel != null) 'deviceLabel': deviceLabel,
        }));
    final access = data['accessToken'] as String?;
    final refresh = data['refreshToken'] as String?;
    if (access != null && refresh != null) {
      await tokenStore.saveTokens(access, refresh);
    }
    return data;
  }

  Future<Map<String, dynamic>> loginOwner({
    required String phone,
    required String password,
    required String deviceId,
    String? deviceLabel,
  }) async {
    final data = await _call(() => _dio.post('/auth/login', data: {
          'phone': phone,
          'password': password,
          'deviceId': deviceId,
          if (deviceLabel != null) 'deviceLabel': deviceLabel,
        }));
    final access = data['accessToken'] as String?;
    final refresh = data['refreshToken'] as String?;
    if (access != null && refresh != null) {
      await tokenStore.saveTokens(access, refresh);
    }
    return data;
  }

  Future<void> logout() async {
    try {
      await _authedCall(() async {
        final token = await tokenStore.getAccessToken();
        return _dio.post(
          '/auth/logout',
          options: Options(headers: {'Authorization': 'Bearer $token'}),
        );
      });
    } finally {
      await tokenStore.clearTokens();
    }
  }

  Future<Map<String, dynamic>> getMyShops() async {
    return _authedCall(() async {
      final token = await tokenStore.getAccessToken();
      return _dio.get('/me/shops', options: Options(headers: {'Authorization': 'Bearer $token'}));
    });
  }

  Future<Map<String, dynamic>> bindShop({
    required String shopId,
    required String displayName,
    String? ownerName,
    required DateTime createdUtc,
  }) async {
    return _authedCall(() async {
      final token = await tokenStore.getAccessToken();
      return _dio.post(
        '/shops/bind',
        data: {
          'shopId': shopId,
          'displayName': displayName,
          if (ownerName != null) 'ownerName': ownerName,
          'zone': 'Asia/Kolkata',
          'currency': 'INR',
          'createdUtc': createdUtc.toUtc().toIso8601String(),
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    });
  }

  Future<Map<String, dynamic>> pushOperations({
    required String shopId,
    required int writerGeneration,
    required List<Map<String, dynamic>> operations,
  }) async {
    return _authedCall(() async {
      final token = await tokenStore.getAccessToken();
      return _dio.post(
        '/shops/$shopId/sync/push',
        data: {
          'schemaVersion': 1,
          'writerGeneration': writerGeneration,
          'operations': operations,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    });
  }

  Future<Map<String, dynamic>> pullChanges({
    required String shopId,
    required int after,
    int? through,
    int limit = 50,
  }) async {
    return _authedCall(() async {
      final token = await tokenStore.getAccessToken();
      return _dio.get(
        '/shops/$shopId/sync/pull',
        queryParameters: {
          'after': after,
          if (through != null) 'through': through,
          'limit': limit,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    });
  }

  Future<Map<String, dynamic>> getOperationReceipt(String shopId, String opId) async {
    return _authedCall(() async {
      final token = await tokenStore.getAccessToken();
      return _dio.get(
        '/shops/$shopId/operations/$opId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    });
  }

  Future<Map<String, dynamic>> resolveConflict({
    required String shopId,
    required String blockedOpId,
    required int blockedLocalSeq,
    required String blockedHash,
    required String resolutionKind,
    required String reason,
  }) async {
    return _authedCall(() async {
      final token = await tokenStore.getAccessToken();
      return _dio.post(
        '/shops/$shopId/sync/resolve',
        data: {
          'blockedOpId': blockedOpId,
          'blockedLocalSeq': blockedLocalSeq,
          'blockedHash': blockedHash,
          'resolutionKind': resolutionKind,
          'reason': reason,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    });
  }

  Future<Map<String, dynamic>> getIntegrity(String shopId) async {
    return _authedCall(() async {
      final token = await tokenStore.getAccessToken();
      return _dio.get(
        '/shops/$shopId/integrity',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    });
  }

  Future<Map<String, dynamic>> getProtection(String shopId) async {
    return _authedCall(() async {
      final token = await tokenStore.getAccessToken();
      return _dio.get(
        '/shops/$shopId/protection',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    });
  }

  Future<Map<String, dynamic>> startRestore(String shopId) async {
    return _authedCall(() async {
      final token = await tokenStore.getAccessToken();
      return _dio.post(
        '/shops/$shopId/restore/start',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    });
  }

  Future<Map<String, dynamic>> fetchRestoreChunk({
    required String shopId,
    required String jobId,
    required String kind,
    required int offset,
    int limit = 100,
  }) async {
    return _authedCall(() async {
      final token = await tokenStore.getAccessToken();
      return _dio.get(
        '/shops/$shopId/restore/$jobId/chunks',
        queryParameters: {'kind': kind, 'offset': offset, 'limit': limit},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    });
  }

  Future<Map<String, dynamic>> listDevices(String shopId) async {
    return _authedCall(() async {
      final token = await tokenStore.getAccessToken();
      return _dio.get(
        '/shops/$shopId/devices',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    });
  }

  Future<Map<String, dynamic>> prepareHandover({
    required String shopId,
    required String targetDeviceId,
    String? targetDeviceLabel,
    required String mode,
  }) async {
    return _authedCall(() async {
      final token = await tokenStore.getAccessToken();
      return _dio.post(
        '/shops/$shopId/devices/prepare',
        data: {
          'targetDeviceId': targetDeviceId,
          if (targetDeviceLabel != null) 'targetDeviceLabel': targetDeviceLabel,
          'mode': mode,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    });
  }

  Future<Map<String, dynamic>> activateHandover({
    required String shopId,
    required String handoverId,
  }) async {
    return _authedCall(() async {
      final token = await tokenStore.getAccessToken();
      return _dio.post(
        '/shops/$shopId/devices/activate',
        data: {'handoverId': handoverId},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    });
  }

  Future<Map<String, dynamic>> _authedCall(Future<Response<dynamic>> Function() fn) async {
    try {
      return await _call(fn);
    } on ApiException catch (e) {
      if (e.httpStatus == 401) {
        final refreshed = await _refreshOnce();
        if (refreshed) {
          return _call(fn);
        }
      }
      rethrow;
    }
  }

  Future<bool> _refreshOnce() async {
    if (_refreshFuture != null) return _refreshFuture!;
    _refreshFuture = () async {
      try {
        final refresh = await tokenStore.getRefreshToken();
        if (refresh == null || refresh.isEmpty) return false;
        final res = await _dio.post('/auth/refresh', data: {'refreshToken': refresh});
        final data = res.data as Map<String, dynamic>;
        final newAccess = data['accessToken'] as String?;
        final newRefresh = data['refreshToken'] as String?;
        if (newAccess != null && newRefresh != null) {
          await tokenStore.saveTokens(newAccess, newRefresh);
          return true;
        }
        return false;
      } catch (_) {
        return false;
      } finally {
        _refreshFuture = null;
      }
    }();
    return _refreshFuture!;
  }

  Future<Map<String, dynamic>> _call(Future<Response<dynamic>> Function() fn) async {
    try {
      final res = await fn();
      return (res.data as Map).cast<String, dynamic>();
    } on DioException catch (e) {
      final status = e.response?.statusCode ?? 0;
      final data = e.response?.data;
      if (data is Map && data['error'] is Map) {
        final err = (data['error'] as Map).cast<String, dynamic>();
        throw ApiException(
          code: err['code'] as String? ?? 'UNKNOWN',
          httpStatus: status,
          retryable: err['retryable'] as bool? ?? (status >= 500 || status == 429),
          traceId: err['traceId'] as String?,
          details: (err['details'] as Map?)?.cast<String, Object?>(),
        );
      }
      throw ApiException(
        code: status == 0 ? 'NETWORK_ERROR' : 'HTTP_$status',
        httpStatus: status,
        retryable: status == 0 || status >= 500 || status == 429,
      );
    }
  }
}
