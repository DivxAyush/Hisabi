import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';

class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  String _pin = '';
  String? _error;
  bool _biometricSupported = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_checkBio);
  }

  Future<void> _checkBio() async {
    final sec = ref.read(securityServiceProvider);
    final bioOn = await sec.isBiometricEnabled();
    final bioSup = await sec.isDeviceBiometricSupported();
    if (mounted) {
      setState(() => _biometricSupported = bioOn && bioSup);
    }
    if (bioOn && bioSup) {
      await _tryBiometric();
    }
  }

  Future<void> _tryBiometric() async {
    final ok = await ref.read(securityServiceProvider).authenticateBiometric('Hisabi unlock karein');
    if (ok && mounted) {
      ref.read(appLockedProvider.notifier).unlock();
      context.go('/home');
    }
  }

  Future<void> _onDigit(String d) async {
    if (_pin.length >= 6) return;
    setState(() {
      _pin += d;
      _error = null;
    });
    if (_pin.length == 6) {
      final res = await ref.read(securityServiceProvider).verifyAppPin(_pin);
      if (!mounted) return;
      if (res.ok) {
        _pin = '';
        ref.read(appLockedProvider.notifier).unlock();
        context.go('/home');
      } else {
        setState(() {
          _pin = '';
          _error = res.cooldownSeconds > 0
              ? 'Bahut galat koshish. ${res.cooldownSeconds}s baad try karein.'
              : 'Galat PIN. Dobara daalein.';
        });
      }
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HisabiColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const Icon(HisabiIcons.lock, size: 40, color: HisabiColors.brand),
              const SizedBox(height: 12),
              const Text('Hisabi unlock karein', style: HisabiType.pageTitle),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(6, (i) {
                  final filled = i < _pin.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? HisabiColors.brand : Colors.transparent,
                      border: Border.all(
                        color: filled ? HisabiColors.brand : HisabiColors.controlBorder,
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                InlineNotice(message: _error!, isError: true),
              ],
              const Spacer(),
              MoneyPad(
                onDigit: _onDigit,
                onDecimal: () {},
                onBackspace: _onBackspace,
              ),
              if (_biometricSupported) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: _tryBiometric,
                  icon: const Icon(HisabiIcons.fingerprint),
                  label: const Text('Fingerprint / Face se kholein'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
