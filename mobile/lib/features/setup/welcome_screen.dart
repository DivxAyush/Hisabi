import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../domain/models.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final strings = ref.watch(stringsProvider);

    return Scaffold(
      backgroundColor: HisabiColors.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: PopupMenuButton<AppLocale>(
                          onSelected: (l) => ref.read(localeProvider.notifier).setLocale(l),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: AppLocale.romanHindi, child: Text('Roman Hindi')),
                            PopupMenuItem(value: AppLocale.hindi, child: Text('हिन्दी')),
                            PopupMenuItem(value: AppLocale.english, child: Text('English')),
                          ],
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: HisabiColors.surface,
                              borderRadius: BorderRadius.circular(HisabiRadii.pill),
                              border: Border.all(color: HisabiColors.controlBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(HisabiIcons.language, size: 18, color: HisabiColors.brand),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    switch (locale) {
                                      AppLocale.romanHindi => 'Roman Hindi',
                                      AppLocale.hindi => 'हिन्दी',
                                      AppLocale.english => 'English',
                                    },
                                    overflow: TextOverflow.ellipsis,
                                    style: HisabiType.label.copyWith(
                                      color: HisabiColors.ink,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Spacer(flex: 2),
                      Image.asset(
                        'assets/brand/hisabi-logo.png',
                        height: 84,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Text(strings.appName, style: HisabiType.pageTitle),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        strings.tagline,
                        textAlign: TextAlign.center,
                        style: HisabiType.pageTitle.copyWith(color: HisabiColors.brand),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        strings.welcomeSubtitle,
                        textAlign: TextAlign.center,
                        style: HisabiType.body.copyWith(color: HisabiColors.muted),
                      ),
                      const Spacer(flex: 3),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => context.push('/setup/shop'),
                          icon: const Icon(HisabiIcons.shop, size: 20),
                          label: Text(strings.createShopCta),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => context.push('/account/verify?mode=restore'),
                          icon: const Icon(HisabiIcons.history, size: 20),
                          label: Text(strings.restoreBookCta),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton.icon(
                        onPressed: () => context.push('/restore?source=portable'),
                        icon: const Icon(HisabiIcons.shieldCheck, size: 18),
                        label: const Text('Restore from .hisabi file'),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        strings.offlineReadyNote,
                        textAlign: TextAlign.center,
                        style: HisabiType.label,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
