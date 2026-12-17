# Hisabi · Apni Dukaan. Apna Hisaab.

Offline-first Indian kirana udhar ledger built with **Flutter (Riverpod + Drift/SQLCipher + GoRouter)**, **Express.js (ESM `.js`)**, and **MongoDB Atlas**.

---

## 1. Environment Setup (`.env`)

Both `.env` files are pre-created locally (and excluded from Git via `.gitignore`):

1. **Backend & MongoDB Atlas (`server/.env`)**
   Open `server/.env` and set your MongoDB Atlas URI and production secrets:
   ```env
   MONGODB_URI=mongodb+srv://<username>:<password>@<cluster>.mongodb.net/hisabi?retryWrites=true&w=majority
   MONGODB_DB_NAME=hisabi
   PORT=4000
   ```
   Reference template: [`server/.env.example`](server/.env.example).

2. **Mobile Backend URL (`mobile/.env`)**
   Open `mobile/.env` and set your Express API URL:
   ```env
   # Android emulator -> http://10.0.2.2:4000/api/v1
   # Physical phone on same Wi-Fi -> http://<YOUR_PC_LAN_IP>:4000/api/v1
   # Production HTTPS -> https://your-api-domain.com/api/v1
   API_BASE_URL=http://10.0.2.2:4000/api/v1
   APP_ENV=development
   ```
   Reference template: [`mobile/.env.example`](mobile/.env.example).
   *(You can also override at build time with `--dart-define=API_BASE_URL=...`.)*

---

## 2. Running the Express API

```powershell
cd server
npm install
npm run indexes:ensure   # creates unique & scoped indexes in MongoDB
npm run dev              # starts Express API on port 4000
```

### Server Automated Tests (including MongoDB Replica-Set Transactions)
```powershell
cd server
npm test
```

### Server Encrypted Backup & Restore Drill
```powershell
cd server
npm run backup:run       # creates AES-256-GCM snapshot in BACKUP_DIR & verifies checksum
npm run backup:drill     # decrypts archive and replays every shop ledger to verify totals
```

---

## 3. Running & Testing the Flutter App

```powershell
cd mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

### Running on Android / Emulator
- Start the Express API (`cd server; npm run dev`) if testing online OTP/sync.
- Offline mode works out of the box with zero internet or backend.
- Android emulator: `API_BASE_URL=http://10.0.2.2:4000/api/v1`
- Physical Android over USB (`adb reverse tcp:4000 tcp:4000`) or LAN IP: `http://<PC_IP>:4000/api/v1`
- `flutter run --dart-define-from-file=.env` (reads `API_BASE_URL` from `mobile/.env`)

---

## 4. Security & Permissions Summary
- **Local Encryption**: Drift/SQLite compiled with `sqlite3` SQLCipher build hook (`PRAGMA key`) and key stored in OS Keystore/Keychain via `flutter_secure_storage`.
- **Android Backup**: `android:allowBackup="false"` prevents raw SQLite files or keys from leaking into unencrypted OS cloud backup.
- **Minimal Permissions**: `INTERNET`, `POST_NOTIFICATIONS` (asked only when enabling daily reminders), `USE_BIOMETRIC` (optional). No contacts, SMS, or location permissions.
- **Production Guard**: `server/src/config/env.js` verifies `MONGODB_URI`, 32+ char JWT secrets, and `BACKUP_ENCRYPTION_KEY` in `NODE_ENV=production` (no SMS/OTP dependency required; owner auth uses scrypt-hashed Phone + Password).

---

## 5. Dukandaar Guide (Hinglish)

1. **Bina internet shuru karein**: App khol kar **Dukaan banayein** dabayein aur dukaan ka naam likhein (jaise *Gupta General Store*).
2. **Naya udhar likhein**: **+ Udhar diya** -> **+ Naya customer** -> naam daalein (jaise *Ayush Gupta*) -> **Save aur udhar likhein**.
3. **Ek saath kai entries**: `23` likh kar **Save aur agla**, phir `45`, `77`, `33` ke baad **Save aur agla**, aur aakhir mein `45` likh kar **₹45 udhar jodein** dabayein. Total **₹223** dikhega.
4. **Paisa milne par**: **− Paisa mila** par `100` likhein. Baaki **₹123** bachega aur FIFO se purane bills pehle chukenge.
5. **Cloud backup aur phone badalna**: Settings -> **Sync aur backup status** -> **Recovery on karein** se apna mobile number verify karein. Offline ke liye Settings -> **Backup & Restore** se encrypted `.hisabi` copy banayein.
