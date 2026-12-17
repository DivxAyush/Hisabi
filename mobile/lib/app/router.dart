import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/icons.dart';
import '../features/customers/customer_form_sheet.dart';
import '../features/customers/customers_screen.dart';
import '../features/customers/quick_picker_sheet.dart';
import '../features/home/home_screen.dart';
import '../features/ledger/correction_sheet.dart';
import '../features/ledger/credit_entry_sheet.dart';
import '../features/ledger/customer_ledger_screen.dart';
import '../features/ledger/entry_detail_screen.dart';
import '../features/ledger/payment_entry_sheet.dart';
import '../features/lock/unlock_screen.dart';
import '../features/recovery/recovery_screen.dart';
import '../features/reports/export_screen.dart';
import '../features/reports/report_drilldown_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/settings/devices_screen.dart';
import '../features/settings/help_screen.dart';
import '../features/settings/issues_screen.dart';
import '../features/settings/protection_screen.dart';
import '../features/settings/reminder_settings_screen.dart';
import '../features/settings/restore_screen.dart';
import '../features/settings/security_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/shop_profile_screen.dart';
import '../features/setup/boot_screen.dart';
import '../features/setup/create_shop_screen.dart';
import '../features/setup/owner_verify_screen.dart';
import '../features/setup/welcome_screen.dart';
import 'providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/boot',
    routes: [
      GoRoute(path: '/boot', builder: (_, _) => const BootScreen()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/setup/shop', builder: (_, _) => const CreateShopScreen()),
      GoRoute(
        path: '/account/verify',
        builder: (_, state) => OwnerVerifyScreen(
          mode: state.uri.queryParameters['mode'] ?? 'protect',
        ),
      ),
      GoRoute(path: '/unlock', builder: (_, _) => const UnlockScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _HisabiMainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, state) => HomeScreen(
                  justCreated: state.uri.queryParameters['justCreated'] == '1',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/customers', builder: (_, _) => const CustomersScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/reports', builder: (_, _) => const ReportsScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/pick-customer',
        builder: (_, state) => QuickPickerScreen(
          mode: state.uri.queryParameters['mode'] ?? 'credit',
          focusSearch: state.uri.queryParameters['focus'] == '1',
        ),
      ),
      GoRoute(
        path: '/customers/form',
        builder: (_, state) => CustomerFormScreen(
          customerId: state.uri.queryParameters['customerId'],
          initialName: state.uri.queryParameters['name'],
          flow: state.uri.queryParameters['flow'] ?? 'customers',
        ),
      ),
      GoRoute(
        path: '/customers/:customerId',
        builder: (_, state) => CustomerLedgerScreen(
          customerId: state.pathParameters['customerId']!,
        ),
      ),
      GoRoute(
        path: '/entry/credit',
        builder: (_, state) => CreditEntryScreen(
          customerId: state.uri.queryParameters['customerId']!,
        ),
      ),
      GoRoute(
        path: '/entry/payment',
        builder: (_, state) => PaymentEntryScreen(
          customerId: state.uri.queryParameters['customerId']!,
        ),
      ),
      GoRoute(
        path: '/entries/:entryId',
        builder: (_, state) => EntryDetailScreen(
          entryId: state.pathParameters['entryId']!,
          customerId: state.uri.queryParameters['customerId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/entries/:entryId/correct',
        builder: (_, state) => CorrectionScreen(
          entryId: state.pathParameters['entryId']!,
          customerId: state.uri.queryParameters['customerId'] ?? '',
          mode: state.uri.queryParameters['mode'] ?? 'edit',
        ),
      ),
      GoRoute(
        path: '/recovery',
        builder: (_, state) => RecoveryScreen(
          initialFilter: state.uri.queryParameters['filter'],
        ),
      ),
      GoRoute(
        path: '/reports/entries',
        builder: (_, state) => ReportDrilldownScreen(
          fromDay: state.uri.queryParameters['from'] ?? '2026-12-01',
          throughDay: state.uri.queryParameters['through'] ?? '2026-12-17',
          initialKind: state.uri.queryParameters['kind'],
        ),
      ),
      GoRoute(
        path: '/export',
        builder: (_, state) => ExportScreen(
          customerId: state.uri.queryParameters['customerId'],
          fromDay: state.uri.queryParameters['from'],
          throughDay: state.uri.queryParameters['through'],
          kindFilter: state.uri.queryParameters['kind'],
        ),
      ),
      GoRoute(path: '/settings/shop', builder: (_, _) => const ShopProfileScreen()),
      GoRoute(path: '/settings/reminders', builder: (_, _) => const ReminderSettingsScreen()),
      GoRoute(path: '/settings/protection', builder: (_, _) => const ProtectionScreen()),
      GoRoute(
        path: '/restore',
        builder: (_, state) => RestoreScreen(
          shopId: state.uri.queryParameters['shopId'],
          ownerId: state.uri.queryParameters['ownerId'],
          source: state.uri.queryParameters['source'] ?? 'all',
        ),
      ),
      GoRoute(path: '/settings/security', builder: (_, _) => const SecurityScreen()),
      GoRoute(path: '/settings/devices', builder: (_, _) => const DevicesScreen()),
      GoRoute(path: '/help', builder: (_, _) => const HelpScreen()),
      GoRoute(
        path: '/recovery/issues',
        builder: (_, state) => IssuesScreen(
          reason: state.uri.queryParameters['reason'],
        ),
      ),
    ],
  );
});

class _HisabiMainShell extends ConsumerWidget {
  const _HisabiMainShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 840;

    final destinations = [
      (icon: HisabiIcons.home, label: strings.tabHome),
      (icon: HisabiIcons.customers, label: strings.tabCustomers),
      (icon: HisabiIcons.reports, label: strings.tabReports),
      (icon: HisabiIcons.settings, label: strings.tabSettings),
    ];

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: (idx) => navigationShell.goBranch(
                idx,
                initialLocation: idx == navigationShell.currentIndex,
              ),
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    label: Text(d.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (idx) => navigationShell.goBranch(
          idx,
          initialLocation: idx == navigationShell.currentIndex,
        ),
        destinations: [
          for (final d in destinations)
            NavigationDestination(
              icon: Icon(d.icon),
              label: d.label,
            ),
        ],
      ),
    );
  }
}
