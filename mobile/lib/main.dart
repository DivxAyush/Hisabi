import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app/providers.dart';
import 'app/router.dart';
import 'core/app_env.dart';
import 'data/local/database.dart';
import 'design/theme.dart';
import 'design/tokens.dart';
import 'services/secure_storage/security_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final env = await AppEnv.load();
  final security = SecurityService(FlutterKeyValueSecretStore());
  final dbKey = await security.getOrCreateDatabaseHexKey();
  final docsDir = await getApplicationDocumentsDirectory();
  final dbFile = File(p.join(docsDir.path, 'hisabi_ledger_v1.sqlite'));

  final database = await HisabiDatabase.openEncrypted(dbFile, dbKey);

  runApp(
    ProviderScope(
      overrides: [
        appEnvProvider.overrideWithValue(env),
        securityServiceProvider.overrideWithValue(security),
        databaseProvider.overrideWithValue(database),
      ],
      child: const HisabiApp(),
    ),
  );
}

class HisabiApp extends ConsumerStatefulWidget {
  const HisabiApp({super.key});

  @override
  ConsumerState<HisabiApp> createState() => _HisabiAppState();
}

class _HisabiAppState extends ConsumerState<HisabiApp> with WidgetsBindingObserver {
  bool _inBackgroundPrivacyCover = false;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _pausedAt ??= DateTime.now();
      setState(() => _inBackgroundPrivacyCover = true);
    } else if (state == AppLifecycleState.resumed) {
      setState(() => _inBackgroundPrivacyCover = false);
      _checkTimeoutLock();
      _pausedAt = null;
    }
  }

  Future<void> _checkTimeoutLock() async {
    final sec = ref.read(securityServiceProvider);
    final pinOn = await sec.isPinEnabled();
    if (!pinOn || _pausedAt == null) return;
    final timeoutSec = await sec.getLockTimeoutSeconds();
    final elapsed = DateTime.now().difference(_pausedAt!).inSeconds;
    if (elapsed >= timeoutSec) {
      ref.read(appLockedProvider.notifier).lock();
      ref.read(routerProvider).go('/unlock');
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Hisabi',
      debugShowCheckedModeBanner: false,
      theme: buildHisabiTheme(),
      routerConfig: router,
      builder: (context, child) {
        if (_inBackgroundPrivacyCover) {
          return const Scaffold(
            backgroundColor: HisabiColors.brand,
            body: Center(
              child: Text(
                'Hisabi',
                style: TextStyle(
                  color: HisabiColors.surface,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        }
        return child ?? const SizedBox.shrink();
      },
    );
  }
}
