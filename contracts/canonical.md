# Hisabi Shared Domain & Canonicalization Contract

## 1. Money Representation
- Unit: **Integer paise** (`1 INR = 100 paise`).
- Dart: `int` (64-bit signed on VM/native) with checked bounds `[1, 90000000000000]` (up to ₹90,000 crore per single entry; wider `BigInt` for all-time aggregates if needed).
- JavaScript / Express: `BigInt` internally, persisted as BSON `Long` (`Int64`) in MongoDB. Never pass monetary amounts through IEEE-754 `Number`.
- JSON Wire Format: Canonical base-10 string of integer paise without leading `+`, whitespace, or decimals (e.g. `"12300"` for ₹123, `"30"` for ₹0.30).

## 2. Strict Decimal Parsing
- Accept standard ASCII digits `0–9` and normalize Devanagari digits `०–९` (`U+0966..U+096F`) to `0–9`.
- Trim outer whitespace; allow unambiguous Indian (`1,23,456.50`) or Western (`123,456.50`) comma grouping on paste ONLY when grouping positions are valid; reject mixed or malformed commas.
- Reject empty, `0`, negative, leading `+` or `-`, exponent notation (`1e5`), bare `.`, more than 2 fractional digits, or non-numeric characters.
- Split at `.`, pad fractional part to 2 digits, concatenate integer + fractional digits, parse directly as `int` / `BigInt`. Never multiply `double` by `100`.

## 3. Chronology & Shop Calendar
- Fixed Shop Timezone for v1: `Asia/Kolkata` (`UTC+05:30`, no DST).
- Business Day: `YYYY-MM-DD` string in `Asia/Kolkata`. Must not exceed shop's current local day (reject future business days).
- Posting Slot (`originalSlot`): Deterministic lexicographic tuple:
  `"<zero-padded-gen-6>:<zero-padded-seq-10>:<zero-padded-ord-4>:<entryId>"`
  Ensures total deterministic ordering across client and server regardless of retry order or timezone travel.

## 4. Canonical Payload Hashing (`SHA-256`)
Both Dart and Node.js compute the exact same SHA-256 hex digest over canonical JSON of an operation:
```json
{
  "baseCustomerVersion": 0,
  "body": { ...keys sorted recursively, null keys omitted... },
  "localSeq": 1,
  "opId": "...",
  "recordedAt": "2026-12-17T04:45:00.000Z",
  "schemaVersion": 1,
  "shopId": "...",
  "type": "ledger.credit",
  "writerGeneration": 1
}
```
Rules:
- Recursively sort object keys lexicographically (UTF-16 code unit / ASCII order).
- Omit keys whose value is `undefined` or `null`.
- Arrays retain order; array elements are canonicalized recursively.
- `recordedAt` normalized to UTC ISO-8601 with milliseconds (`YYYY-MM-DDTHH:mm:ss.sssZ`).
- All paise values serialized as canonical strings.
- Exclude transient transport fields (auth token, retry count, request ID).

## 5. Operation Types (`schemaVersion: 1`)
- `shop.bootstrap`: Initial shop creation + profile + default reminder rules.
- `shop.profile.update`: Update `displayName`, optional `ownerName`.
- `shop.reminders.update`: Update `enabled`, `timeMinutes`, `firstDays`, `overdueDays`, `criticalDays`, `privateNotification`.
- `customer.create`: Create customer with optional `opening` event atomically.
- `customer.update`: Update customer `name`, `phone`, `hint`, `limitPaise`.
- `customer.reminder.update`: Update customer-level `muted` or `snoozeUntilDay`.
- `ledger.credit`: Append one `credit` event.
- `ledger.payment`: Append one `payment` event with optional `mode` (`cash|upi|bank|other`).
- `ledger.reverse`: Append one `reversal` event targeting `targetEntryId` with `reason`.
- `ledger.correct`: Append one `reversal` event + one replacement event (`credit` / `payment` / `opening`) atomically in original slot.
