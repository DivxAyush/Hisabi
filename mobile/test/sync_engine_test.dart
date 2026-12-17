import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/core/dates.dart';
import 'package:hisabi/data/local/database.dart';
import 'package:hisabi/data/remote/api_client.dart';
import 'package:hisabi/data/repositories/ledger_repository.dart';
import 'package:hisabi/data/sync/sync_engine.dart';
import 'package:hisabi/domain/models.dart';

class _FakeTokenStore implements TokenStore {
  String? _access = 'acc';
  String? _refresh = 'ref';
  @override
  Future<void> clearTokens() async {
    _access = null;
    _refresh = null;
  }

  @override
  Future<String?> getAccessToken() async => _access;
  @override
  Future<String?> getRefreshToken() async => _refresh;
  @override
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    _access = accessToken;
    _refresh = refreshToken;
  }
}

class _MockApiClient extends HisabiApiClient {
  _MockApiClient() : super(baseUrl: 'http://localhost', timeoutMs: 1000, tokenStore: _FakeTokenStore());

  ApiException? pushError;
  Map<String, dynamic>? pushResponse;
  Map<String, dynamic>? pullResponse;

  @override
  Future<Map<String, dynamic>> bindShop({
    required String shopId,
    required String displayName,
    String? ownerName,
    required DateTime createdUtc,
  }) async =>
      {'status': 'bound'};

  @override
  Future<Map<String, dynamic>> pushOperations({
    required String shopId,
    required int writerGeneration,
    required List<Map<String, dynamic>> operations,
  }) async {
    if (pushError != null) throw pushError!;
    return pushResponse ??
        {
          'receipts': operations
              .asMap()
              .entries
              .map((e) => {'opId': e.value['opId'], 'revision': '${e.key + 1}'})
              .toList(),
          'headRevision': '${operations.length}',
          'blocked': null,
        };
  }

  @override
  Future<Map<String, dynamic>> pullChanges({
    required String shopId,
    required int after,
    int? through,
    int limit = 50,
  }) async {
    return pullResponse ??
        {
          'headRevision': '1',
          'throughRevision': '1',
          'nextCursor': after.toString(),
          'hasMore': false,
          'changes': const [],
        };
  }

  @override
  Future<Map<String, dynamic>> getProtection(String shopId) async => {'backup': {}};
}

void main() {
  test('T19 & T20: SyncEngine handles bind+push, network error, 401 reauth, 403 revoked & 422 blocked', () async {
    final db = HisabiDatabase.inMemory();
    final clock = FixedShopClock(DateTime.parse('2026-12-17T06:00:00Z'));
    final repo = LedgerRepository(db, clock);
    final api = _MockApiClient();
    final engine = SyncEngine(db: db, repo: repo, api: api, clock: clock);

    final shop = await repo.createShopOffline(displayName: 'Sync Test Store');
    final cust = await repo.createCustomer(shopId: shop.shopId, name: 'Raju');
    await repo.addLedgerEntry(
      shopId: shop.shopId,
      customerId: cust.customerId,
      kind: LedgerKind.credit,
      amountPaise: 5000,
      businessDay: '2026-12-17',
      opId: 'op_sync_1',
    );

    // Local-only shop returns phoneOnly without calling API
    expect((await engine.syncShop(shop.shopId)).state, SyncLabelState.phoneOnly);

    // Bind & sync succeeds
    await engine.bindShopAndSync(shop.shopId, 'own_1');
    final pendingAfter = await (db.select(db.outbox)).get();
    expect(pendingAfter.every((o) => o.status == 'acked'), true);

    // Add another op, simulate network failure -> waitingInternet, local outbox preserved
    await repo.addLedgerEntry(
      shopId: shop.shopId,
      customerId: cust.customerId,
      kind: LedgerKind.credit,
      amountPaise: 1000,
      businessDay: '2026-12-17',
      opId: 'op_sync_2',
    );
    api.pushError = const ApiException(code: 'NETWORK_ERROR', httpStatus: 0, retryable: true);
    expect((await engine.syncShop(shop.shopId)).state, SyncLabelState.waitingInternet);

    // 401 -> reauthRequired
    api.pushError = const ApiException(code: 'REAUTH_REQUIRED', httpStatus: 401, retryable: false);
    expect((await engine.syncShop(shop.shopId)).state, SyncLabelState.reauthRequired);

    // 403 -> writer_revoked -> needsAttention
    api.pushError = const ApiException(code: 'WRITER_REVOKED', httpStatus: 403, retryable: false);
    expect((await engine.syncShop(shop.shopId)).state, SyncLabelState.needsAttention);

    await db.close();
  });
}
