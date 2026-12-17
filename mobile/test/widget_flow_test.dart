import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/app/providers.dart';
import 'package:hisabi/core/dates.dart';
import 'package:hisabi/data/local/database.dart';
import 'package:hisabi/main.dart';
import 'package:hisabi/services/secure_storage/security_service.dart';

Widget _buildTestApp({
  required HisabiDatabase db,
  required FixedShopClock clock,
  required SecurityService security,
}) {
  return ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(clock),
      securityServiceProvider.overrideWithValue(security),
    ],
    child: const HisabiApp(),
  );
}

Future<void> _settleFrames(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Full offline UI acceptance journey: Welcome -> Create Shop -> Ayush 23+45+77+33+45 -> Pay 100 -> ₹123',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = HisabiDatabase.inMemory();
    final clock = FixedShopClock(DateTime.parse('2026-12-17T06:00:00Z'));
    final security = SecurityService(MemoryKeyValueSecretStore());

    await tester.pumpWidget(_buildTestApp(db: db, clock: clock, security: security));
    await _settleFrames(tester);

    // S02 Welcome
    expect(find.text('Apni Dukaan. Apna Hisaab.'), findsOneWidget);
    await tester.tap(find.text('Dukaan banayein'));
    await _settleFrames(tester);

    // S03 Create shop
    await tester.enterText(find.byType(TextField).first, 'Gupta General Store');
    await tester.tap(find.text('Shuru karein'));
    await _settleFrames(tester);

    // S06 Home with empty ₹0 and local-only strip
    expect(find.text('Gupta General Store'), findsOneWidget);
    expect(find.text('₹0'), findsAtLeastNWidgets(1));
    expect(find.text('Abhi sirf is phone par hai · Recovery on karein'), findsOneWidget);

    // Add Ayush Gupta via Naya customer
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await _settleFrames(tester);
    await tester.tap(find.text('+ Naya customer'));
    await _settleFrames(tester);

    // S09 Add customer
    await tester.enterText(find.byType(TextField).first, 'Ayush Gupta');
    await tester.tap(find.text('Save aur udhar likhein'));
    await _settleFrames(tester);

    // S11 Consecutive credit entry: 23 [+] 45 [+] 77 [+] 33 [+] 45 [Save]
    Future<void> tapDigits(String digits) async {
      for (final ch in digits.split('')) {
        await tester.tap(find.text(ch).last);
        await tester.pump();
      }
    }

    for (final amt in ['23', '45', '77', '33']) {
      await tapDigits(amt);
      await tester.tap(find.text('Save aur agla'));
      await _settleFrames(tester);
    }

    await tapDigits('45');
    await tester.tap(find.text('₹45 udhar jodein'));
    await _settleFrames(tester);

    // Back on S06 Home -> should show ₹223!
    expect(find.text('₹223'), findsAtLeastNWidgets(2));

    // Clear 8s Undo SnackBar before tapping customer row underneath
    ScaffoldMessenger.of(tester.element(find.text('Gupta General Store'))).clearSnackBars();
    await _settleFrames(tester);

    // Open Ayush ledger
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await _settleFrames(tester);
    await tester.tap(find.text('Ayush Gupta').first);
    await _settleFrames(tester);
    expect(find.text('Ayush Gupta se lena hai'), findsOneWidget);

    // Tap Paisa mila -> pay ₹100
    await tester.tap(find.text('Paisa mila'));
    await _settleFrames(tester);
    await tapDigits('100');
    await tester.tap(find.text('₹100 mila'));
    await _settleFrames(tester);

    // S10 Ledger -> shows ₹123!
    expect(find.text('₹123'), findsAtLeastNWidgets(1));
    expect(find.textContaining('= ₹123'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(() => db.close());
  });

  testWidgets('Compact 320x568 viewport & 200% text scale renders Welcome without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = HisabiDatabase.inMemory();
    final clock = FixedShopClock(DateTime.parse('2026-12-17T06:00:00Z'));
    final security = SecurityService(MemoryKeyValueSecretStore());

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
        child: _buildTestApp(db: db, clock: clock, security: security),
      ),
    );
    await _settleFrames(tester);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(() => db.close());
  });
}
