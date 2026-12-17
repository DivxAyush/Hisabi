import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';

class SecurityScreen extends ConsumerStatefulWidget {
  const SecurityScreen({super.key});

  @override
  ConsumerState<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends ConsumerState<SecurityScreen> {
  bool _pinEnabled = false;
  bool _bioEnabled = false;
  bool _bioSupported = false;
  int _timeoutSec = 0;
  final _pin1Ctrl = TextEditingController();
  final _pin2Ctrl = TextEditingController();
  String? _msg;
  String? _err;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final sec = ref.read(securityServiceProvider);
    final p = await sec.isPinEnabled();
    final b = await sec.isBiometricEnabled();
    final bs = await sec.isDeviceBiometricSupported();
    final t = await sec.getLockTimeoutSeconds();
    if (mounted) {
      setState(() {
        _pinEnabled = p;
        _bioEnabled = b;
        _bioSupported = bs;
        _timeoutSec = t;
      });
    }
  }

  @override
  void dispose() {
    _pin1Ctrl.dispose();
    _pin2Ctrl.dispose();
    super.dispose();
  }

  Future<void> _savePin() async {
    final p1 = _pin1Ctrl.text.trim();
    final p2 = _pin2Ctrl.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(p1)) {
      setState(() => _err = '6-digit number PIN daalein.');
      return;
    }
    if (p1 != p2) {
      setState(() => _err = 'Dono PIN match nahi hote.');
      return;
    }
    await ref.read(securityServiceProvider).setAppPin(p1);
    _pin1Ctrl.clear();
    _pin2Ctrl.clear();
    setState(() {
      _pinEnabled = true;
      _err = null;
      _msg = '6-digit app PIN enable ho gaya.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final shop = ref.watch(activeShopProvider).value;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(HisabiIcons.back)),
        title: const Text('App lock & security'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (shop != null && !shop.isBound)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: InlineNotice(
                  message: 'Yeh dukaan abhi cloud se judi nahi hai. PIN bhoolne par local-only book reset karne ke liye phone verification zaruri hogi.',
                ),
              ),
            const InlineNotice(
              message: 'App lock sirf is phone ko unlock karta hai; cloud account ownership phone number aur password se hoti hai.',
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_pinEnabled ? 'PIN badlein ya band karein' : '6-digit App PIN lagayein',
                        style: HisabiType.sectionTitle),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _pin1Ctrl,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(labelText: 'Naya 6-digit PIN'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _pin2Ctrl,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(labelText: 'Confirm 6-digit PIN'),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: _savePin,
                            child: Text(_pinEnabled ? 'Change PIN' : 'Enable PIN'),
                          ),
                        ),
                        if (_pinEnabled) ...[
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () async {
                              await ref.read(securityServiceProvider).disableAppPin();
                              setState(() {
                                _pinEnabled = false;
                                _bioEnabled = false;
                                _msg = 'App PIN band ho gaya.';
                              });
                            },
                            child: const Text('Disable'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_pinEnabled) ...[
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    if (_bioSupported)
                      SwitchListTile(
                        secondary: const Icon(HisabiIcons.fingerprint),
                        title: const Text('Fingerprint / Face unlock'),
                        value: _bioEnabled,
                        onChanged: (v) async {
                          final sec = ref.read(securityServiceProvider);
                          if (v) {
                            final ok = await sec.authenticateBiometric('Biometric enable karein');
                            if (!ok) return;
                          }
                          await sec.setBiometricEnabled(v);
                          setState(() => _bioEnabled = v);
                        },
                      ),
                    ListTile(
                      leading: const Icon(HisabiIcons.clock),
                      title: const Text('Auto-lock timeout'),
                      trailing: DropdownButton<int>(
                        value: _timeoutSec,
                        items: const [
                          DropdownMenuItem(value: 0, child: Text('Immediately')),
                          DropdownMenuItem(value: 60, child: Text('1 minute')),
                          DropdownMenuItem(value: 300, child: Text('5 minutes')),
                        ],
                        onChanged: (v) async {
                          if (v == null) return;
                          await ref.read(securityServiceProvider).setLockTimeoutSeconds(v);
                          setState(() => _timeoutSec = v);
                        },
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(HisabiIcons.lock, color: HisabiColors.brand),
                      title: const Text('Lock now'),
                      onTap: () {
                        ref.read(appLockedProvider.notifier).lock();
                        context.go('/unlock');
                      },
                    ),
                  ],
                ),
              ),
            ],
            if (_err != null) ...[
              const SizedBox(height: 10),
              InlineNotice(message: _err!, isError: true),
            ],
            if (_msg != null) ...[
              const SizedBox(height: 10),
              InlineNotice(message: _msg!),
            ],
          ],
        ),
      ),
    );
  }
}
