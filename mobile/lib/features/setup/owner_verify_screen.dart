import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/errors.dart';
import '../../core/phone.dart';
import '../../data/remote/api_client.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';

class OwnerVerifyScreen extends ConsumerStatefulWidget {
  const OwnerVerifyScreen({super.key, this.mode = 'protect'});

  final String mode; // protect | restore | reauth | handover

  @override
  ConsumerState<OwnerVerifyScreen> createState() => _OwnerVerifyScreenState();
}

class _OwnerVerifyScreenState extends ConsumerState<OwnerVerifyScreen> {
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  late bool _isRegister;
  bool _obscurePassword = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _isRegister = widget.mode == 'protect';
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  String get _title => switch (widget.mode) {
        'restore' => 'Purana hisaab wapas laayein',
        'reauth' => 'Dobara login karein',
        'handover' => 'Naya phone jodein',
        _ => _isRegister ? 'Cloud recovery account banayein' : 'Account mein login karein',
      };

  Future<void> _submit() async {
    if (_busy) return;
    final password = _passwordCtrl.text;
    if (password.length < 6) {
      setState(() => _error = 'Kam se kam 6 characters ka password daalein.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final normalized = normalizeIndianMobile(_phoneCtrl.text);
      final repo = ref.read(ledgerRepositoryProvider);
      final deviceId = await repo.getOrCreateDeviceId();
      final api = ref.read(apiClientProvider);

      final res = _isRegister
          ? await api.registerOwner(
              phone: normalized,
              password: password,
              deviceId: deviceId,
              deviceLabel: 'Hisabi Mobile',
            )
          : await api.loginOwner(
              phone: normalized,
              password: password,
              deviceId: deviceId,
              deviceLabel: 'Hisabi Mobile',
            );

      final ownerId = res['ownerId'] as String;
      final cloudShops = (res['shops'] as List?)?.cast<Map<String, dynamic>>() ?? const [];

      if (widget.mode == 'restore') {
        if (cloudShops.isEmpty) {
          setState(() => _error = ref.read(stringsProvider).noOldBookFound);
          return;
        }
        final firstShopId = cloudShops.first['shopId'] as String;
        if (mounted) context.go('/restore?shopId=$firstShopId&ownerId=$ownerId');
        return;
      }

      final localShop = await repo.getActiveShop();
      if (localShop != null) {
        if (widget.mode == 'reauth') {
          await ref.read(syncEngineProvider).syncShop(localShop.shopId);
          ref.read(dataRevisionProvider.notifier).bump();
          if (mounted) context.go('/home');
          return;
        }
        await ref.read(syncEngineProvider).bindShopAndSync(localShop.shopId, ownerId);
        ref.read(dataRevisionProvider.notifier).bump();
        if (mounted) context.go('/home');
      } else {
        if (mounted) context.go('/setup/shop');
      }
    } on DomainException catch (e) {
      setState(() => _error = e.message);
    } on ApiException catch (e) {
      if (e.code == 'SHOP_ALREADY_BOUND_OTHER') {
        if (mounted) context.go('/recovery/issues?reason=duplicate_account_shop');
        return;
      }
      if (e.code == 'ACCOUNT_EXISTS') {
        setState(() {
          _isRegister = false;
          _error = 'Is number par account pehle se hai. Login karein.';
        });
        return;
      }
      if (e.code == 'INVALID_CREDENTIALS') {
        setState(() => _error = 'Mobile number ya password galat hai.');
        return;
      }
      setState(() => _error = e.code == 'NETWORK_ERROR'
          ? 'Internet nahi hai. Connect karke dobara koshish karein.'
          : 'Login fail hua (${e.code}).');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(HisabiIcons.back),
        ),
        title: Text(_title),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                const Icon(HisabiIcons.phone, color: HisabiColors.brand),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Apna mobile number aur password daalein. Cloud backup aur restore isi account se chalega.',
                    style: HisabiType.body.copyWith(color: HisabiColors.muted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: true, label: Text('Naya account')),
                ButtonSegment(value: false, label: Text('Login')),
              ],
              selected: {_isRegister},
              onSelectionChanged: (s) => setState(() {
                _isRegister = s.first;
                _error = null;
              }),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Mobile number',
                prefixText: '+91 ',
                hintText: '9876543210',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordCtrl,
              obscureText: _obscurePassword,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Password (kam se kam 6 chars)',
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(_obscurePassword ? HisabiIcons.eye : HisabiIcons.eyeOff),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _busy ? null : _submit,
                child: Text(_busy ? '...' : (_isRegister ? 'Account banayein aur sync karein' : 'Login karein')),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              InlineNotice(message: _error!, isError: true),
            ],
          ],
        ),
      ),
    );
  }
}
