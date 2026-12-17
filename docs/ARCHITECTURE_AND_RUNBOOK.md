# Hisabi · Data Dictionary, Conflict Policy, Threat Review & Recovery Runbook

## 1. Data Dictionary

### Local Encrypted SQLite (Drift + SQLCipher)
| Table | Purpose | Key Invariant |
|---|---|---|
| `shops` | Shop identity, `bindingState` (`local_only`/`bound`), `zone` (`Asia/Kolkata`), `currency` (`INR`) | Single active shop per v1 store |
| `customers` | Customer profile, `normalizedName`, optional `phone`/`hint`/`limitPaise`, `localRef` (`#001`) | Unique `(shopId, localRef)`; never keyed by name/phone |
| `operations` | Immutable client operation journal `(shopId, opId)` with `payloadHash` | Unique `(shopId, generation, localSeq)` |
| `ledger_events` | Append-only economic events (`original`, `reversal`, `replacement`) | Partial unique `(shopId, targetId)` for `reversal` |
| `effective_entries` | Resolved active entries in chronological `(businessDay, originalSlot)` order | Rebuilt deterministically from `ledger_events` |
| `open_lots` | Remaining unpaid credit/opening principal lots (`remainingPaise > 0`) | `SUM(remainingPaise) == customer_balances.balancePaise` |
| `allocations` | Derived FIFO mapping `(paymentId, sourceEntryId, appliedPaise)` | Rebuilt deterministically on payment/correction |
| `customer_balances` | Derived current balance, `oldestDay`, `status` (`new`/`open`/`settled`) | Derived cache only; repairable from `ledger_events` |
| `daily_totals` | Derived per-day aggregates (`introducedOpeningPaise`, `creditPaise`, `paidPaise`) | Rebuilt atomically on write/correction |
| `outbox` | Ordered pending sync queue (`pending`, `blocked`, `acked`, `resolved`) | Transactional with local write |
| `sync_states` | `generation`, `nextLocalSeq`, `cursor`, `serverHeadRevision`, timestamps | Single writer lease tracking |
| `reminder_rules` | Shop thresholds (`8/16/31`) & per-customer `muted`/`snoozeUntilDay` | Thresholds affect labels only, never balances |
| `notification_schedules` | Rolling 7-day owner-only notification tracking | Stable per `(shopId, localDay)` |
| `local_preferences` | Locale, privacy mask, haptics, `installation_id`, `shop_created_marker` | No plaintext secrets or PINs |
| `restore_journals` | Staged restore checkpointing | Prevents unverified partial restore activation |

---

## 2. Conflict & Sync Policy
1. **Idempotent Retries**: Every client mutation carries a draft-bound `opId` and canonical SHA-256 `payloadHash`. Re-sending the same `opId` + `payloadHash` returns the original receipt without side effects.
2. **Idempotency Conflict (`IDEMPOTENCY_CONFLICT`)**: Same `opId` with a different `payloadHash` is rejected (`409` / blocked) without touching balances.
3. **Single Active Writer (`WRITER_REVOKED`)**: Only the active `(deviceId, writerGeneration)` may push new sequences. Handover freezes the old writer and increments `writerGeneration`.
4. **Sequence Gap (`SEQUENCE_GAP`)**: Operations must arrive in strict `expectedWriterSeq` order.
5. **No Last-Write-Wins on Money**: Economic entries are never overwritten by wall-clock timestamps; corrections append a `reversal` + optional `replacement` in the original chronological slot.

---

## 3. Threat Review
- **Transport & Secrets**: Production enforces TLS, non-default JWT secrets >= 32 chars, non-dev OTP adapter, and restricted CORS (`server/src/config/env.js`).
- **Token Replay**: Refresh token rotation checks `rotatedAt` and revokes the entire `tokenFamilyId` immediately upon replay (`auth.routes.js`).
- **NoSQL Injection**: `rejectMongoOperators` blocks `$`-prefixed or dotted keys; Zod `.strict()` rejects unknown fields.
- **Spreadsheet Formula Injection**: `ExportService.sanitizeSpreadsheetText` prefixes `' ` on leading `=`, `+`, `-`, `@` (including after leading whitespace/control chars).
- **Local Data at Rest**: SQLite encrypted with `PRAGMA key` (`sqlite3` SQLCipher hook) with random 256-bit key in OS Keystore/Keychain; `android:allowBackup="false"` disables unencrypted OS cloud backup.
- **Privacy**: Reminders default to private lock-screen text (`Hisabi · Aaj ka baaki check karein`); customer phones and notes are excluded from exports by default.

---

## 4. Recovery Runbook
1. **Lost Phone (Cloud Bound)**: Log in on new phone via OTP (`/account/verify?mode=restore`) -> preview cloud manifest -> staged restore (`/restore`) -> activate new writer generation. If old phone reconnects later, its unsent ops are quarantined for owner review rather than silently discarded or duplicated.
2. **Local-Only Phone Loss Prevention**: Export `.hisabi` encrypted portable copy via Settings -> Backup & Restore (`PortableBackupService`). Verify passphrase before storing off-device.
3. **Server Backup & Drill**: Run `npm run backup:run` daily to generate an AES-256-GCM snapshot outside MongoDB; run `npm run backup:drill` to decrypt and replay every ledger independently.
4. **Derived Balance Mismatch**: Run `Verify & Repair Local Totals` in `/recovery/issues` (`repairDerivedProjectionsIfNeeded`), which locks writes in a SQLite transaction and recomputes balances, lots, allocations, and daily totals strictly from `ledger_events`.
