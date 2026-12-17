import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../design/tokens.dart';

class BootScreen extends ConsumerStatefulWidget {
  const BootScreen({super.key});

  @override
  ConsumerState<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends ConsumerState<BootScreen> {
  String? _statusText;

  @override
  void initState() {
    super.initState();
    Future.microtask(_bootstrap);
  }

  Future<void> _bootstrap() async {
    try {
      final db = ref.read(databaseProvider);
      final repo = ref.read(ledgerRepositoryProvider);
      final sec = ref.read(securityServiceProvider);
      final strings = ref.read(stringsProvider);

      if (mounted) {
        setState(() => _statusText = strings.loadingBook);
      }

      // Check installation marker vs existing shop (S01: detect suspiciously missing DB)
      final marker = await (db.select(db.localPreferences)
            ..where((t) => t.prefKey.equals('shop_created_marker')))
          .getSingleOrNull();
      final shop = await repo.getActiveShop();

      if (marker != null && shop == null) {
        if (mounted) context.go('/recovery/issues?reason=missing_shop_db');
        return;
      }

      if (shop == null) {
        if (mounted) context.go('/welcome');
        return;
      }

      // Repair derived projections silently if interrupted write occurred
      await repo.repairDerivedProjectionsIfNeeded(shop.shopId);

      final pinEnabled = await sec.isPinEnabled();
      if (pinEnabled) {
        ref.read(appLockedProvider.notifier).lock();
        if (mounted) context.go('/unlock');
        return;
      }

      if (mounted) context.go('/home');
    } catch (_) {
      if (mounted) context.go('/recovery/issues?reason=boot_failure');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HisabiColors.brand,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  'assets/brand/hisabi-app-icon.png',
                  width: 96,
                  height: 96,
                  errorBuilder: (_, _, _) => const Text(
                    'H',
                    style: TextStyle(fontSize: 64, fontWeight: FontWeight.w800, color: HisabiColors.surface),
                  ),
                ),
              ),
              if (_statusText != null) ...[
                const SizedBox(height: 16),
                Text(
                  _statusText!,
                  style: HisabiType.body.copyWith(color: HisabiColors.mint),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
