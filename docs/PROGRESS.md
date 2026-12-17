# Hisabi · Implementation & Verification Progress

**Approved Brand**: Hisabi · Apni Dukaan. Apna Hisaab.  
**Stack**: Flutter 3.50.3 (Riverpod + Drift/SQLCipher + go_router) · Express.js (ESM `.js`) · MongoDB Atlas  
**Last Verified**: 2026-12-17

---

## Milestone Matrix (M0–M6)

| Milestone | Scope | Status | Verification Evidence | Blockers / Notes |
|---|---|---|---|---|
| **M0 · Baseline** | Workspace, approved `brand/` + `qa/`, `.env` & `.env.example`, design tokens, localization, contracts | `DONE` | `server/.env`, `mobile/.env`, `contracts/`, `brand/`, `qa/` verified | — |
| **M1 · Money first** | Integer/BigInt paise, strict parser, `Asia/Kolkata` chronology, FIFO, corrections, reporting, Drift encrypted SQLite, outbox | `DONE` | `domain_engine_test.dart` (4/4), `ledger_engine.test.js` (8/8) | — |
| **M2 · Usable offline shop** | S01–S03, S06–S14, shop setup, consecutive entries, partial collection, settled/reopen, undo | `DONE` | `repository_and_backup_test.dart` + `widget_flow_test.dart` (Ayush ₹23+45+77+33+45−₹100=₹123) | — |
| **M3 · Daily usefulness** | S15–S21, S26, notifications, locale variants, reports chart, PDF & XLSX | `DONE` | Verified PDF (`Inter`+`NotoSansDevanagari`), XLSX formula sanitization, snooze/notifications | Physical device notification delivery not hardware-tested |
| **M4 · Authenticated sync** | Express API, MongoDB replica-set transactions, OTP auth, S04–S05, S22, S24–S25, sync & conflict review | `DONE` | `api_integration.test.js` (MongoMemoryReplSet) + `sync_engine_test.dart` | Real MongoDB Atlas URI & live SMS provider to be supplied in `server/.env` |
| **M5 · Recovery** | S23, S27, `.hisabi` encrypted backup/restore, device handover, server backup job & restore drill | `DONE` | `.hisabi` AES-GCM encrypt/decrypt/tamper tests + server `backup:run` / `backup:drill` tests | — |
| **M6 · Polish and proof** | Responsive viewports (`320x568` @ 200% scale, `360x800`, `840` rail), `flutter analyze`, full test pass & docs | `DONE` | `flutter test` (10/10), `npm test` (10/10), `flutter analyze` (0 errors/warnings) | Android `cmdline-tools` not installed on machine for APK build; iOS requires macOS |

---

## Screen Matrix (S01–S27)

| ID | Screen / Sheet | Route | Implementation Path | Status |
|---|---|---|---|---|
| S01 | Launch and route guard | `/boot` | `mobile/lib/features/setup/boot_screen.dart` | `IMPLEMENTED` |
| S02 | Welcome and language | `/welcome` | `mobile/lib/features/setup/welcome_screen.dart` | `TESTED` |
| S03 | Create shop | `/setup/shop` | `mobile/lib/features/setup/create_shop_screen.dart` | `TESTED` |
| S04 | Owner verification | `/account/verify` | `mobile/lib/features/setup/owner_verify_screen.dart` | `IMPLEMENTED` |
| S05 | App lock | `/unlock` | `mobile/lib/features/lock/unlock_screen.dart` | `IMPLEMENTED` |
| S06 | Home | `/home` | `mobile/lib/features/home/home_screen.dart` | `TESTED` |
| S07 | Quick customer picker | `/pick-customer` | `mobile/lib/features/customers/quick_picker_sheet.dart` | `IMPLEMENTED` |
| S08 | Customers | `/customers` | `mobile/lib/features/customers/customers_screen.dart` | `IMPLEMENTED` |
| S09 | Add or edit customer | `/customers/form` | `mobile/lib/features/customers/customer_form_sheet.dart` | `TESTED` |
| S10 | Customer ledger | `/customers/:customerId` | `mobile/lib/features/ledger/customer_ledger_screen.dart` | `TESTED` |
| S11 | Add udhar / consecutive entries | `/entry/credit` | `mobile/lib/features/ledger/credit_entry_sheet.dart` | `TESTED` |
| S12 | Paisa mila / payment | `/entry/payment` | `mobile/lib/features/ledger/payment_entry_sheet.dart` | `TESTED` |
| S13 | Entry detail and audit trail | `/entries/:entryId` | `mobile/lib/features/ledger/entry_detail_screen.dart` | `IMPLEMENTED` |
| S14 | Correction and Undo | `/entries/:entryId/correct` | `mobile/lib/features/ledger/correction_sheet.dart` | `IMPLEMENTED` |
| S15 | Recovery list and reminder detail | `/recovery` | `mobile/lib/features/recovery/recovery_screen.dart` | `IMPLEMENTED` |
| S16 | Reports overview | `/reports` | `mobile/lib/features/reports/reports_screen.dart` | `IMPLEMENTED` |
| S17 | Report drill-down | `/reports/entries` | `mobile/lib/features/reports/report_drilldown_screen.dart` | `IMPLEMENTED` |
| S18 | Statement preview, Excel, PDF & share | `/export` | `mobile/lib/features/reports/export_screen.dart` | `IMPLEMENTED` |
| S19 | Settings | `/settings` | `mobile/lib/features/settings/settings_screen.dart` | `IMPLEMENTED` |
| S20 | Shop profile, language & prefs | `/settings/shop` | `mobile/lib/features/settings/shop_profile_screen.dart` | `IMPLEMENTED` |
| S21 | Reminder settings | `/settings/reminders` | `mobile/lib/features/settings/reminder_settings_screen.dart` | `IMPLEMENTED` |
| S22 | Sync and backup status | `/settings/protection` | `mobile/lib/features/settings/protection_screen.dart` | `IMPLEMENTED` |
| S23 | Restore and phone change | `/restore` | `mobile/lib/features/settings/restore_screen.dart` | `IMPLEMENTED` |
| S24 | App lock and device security | `/settings/security` | `mobile/lib/features/settings/security_screen.dart` | `IMPLEMENTED` |
| S25 | Account, devices & safe sign-out | `/settings/devices` | `mobile/lib/features/settings/devices_screen.dart` | `IMPLEMENTED` |
| S26 | Help, privacy and About | `/help` | `mobile/lib/features/settings/help_screen.dart` | `IMPLEMENTED` |
| S27 | Data needs attention | `/recovery/issues` | `mobile/lib/features/settings/issues_screen.dart` | `IMPLEMENTED` |

---

## Automated Acceptance Coverage Summary

- **Server (`cd server && npm test`)**: **10/10 passed**
  - `test/ledger_engine.test.js`: T02–T04, T09, T10, T11, T12, T15, T17, T18 (`qa/hisabi_cases.json` 15-event & 3-period suite), T36 seeded randomized tests, canonical SHA-256 operation hash.
  - `test/api_integration.test.js` (`MongoMemoryReplSet`): T03, T06, T07, T22, T25, T29, T31, T35 (OTP single-use/prod bypass block, idempotent shop bind & push, `IDEMPOTENCY_CONFLICT`, cross-owner 403 isolation, device handover revoking old writer, encrypted backup & restore drill, refresh token replay detection).
- **Mobile (`cd mobile && flutter test`)**: **10/10 passed**
  - `test/domain_engine_test.dart`: T09, T11, T12, T15, T17, T18 (`qa/hisabi_cases.json` exact parity with JS), T36.
  - `test/repository_and_backup_test.dart`: T01, T02, T03, T04, T05, T08, T10, T13, T14, T16, T21 (`.hisabi` AES-GCM encrypt/decrypt/wrong-key/truncation), T24 (derived mismatch repair), T26 (PDF with `Inter` + `NotoSansDevanagari` & XLSX formula-injection sanitization), T27/T34 (PIN PBKDF2 + cooldown), T28 (5,000 synthetic customers search < 150 ms).
  - `test/sync_engine_test.dart`: T19, T20 (bind + push, offline `waitingInternet`, `401 reauthRequired`, `403 writer_revoked`).
  - `test/widget_flow_test.dart`: Full UI journey (`Welcome -> Gupta General Store -> Ayush Gupta -> 23 [+] 45 [+] 77 [+] 33 [+] 45 [Save] -> ₹223 -> Pay ₹100 -> ₹123`) + `320x568` @ 200% text scale overflow verification.
- **Static Analysis (`cd mobile && flutter analyze`)**: 0 errors, 0 warnings (48 info-level framework style/deprecation hints in Flutter 3.50.3).
