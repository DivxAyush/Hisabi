import 'dart:async';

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
  final _otpCtrl = TextEditingController();

  String? _challengeId;
  String? _maskedPhone;
  String? _devOtpPreview;
  int _resendSec = 0;
  Timer? _timer;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _timer?.cancel();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  String get _title => switch (widget.mode) {
        'restore' => 'Purana hisaab wapas laayein',
        'reauth' => 'Dobara login karein',
        'handover' => 'Naya phone jodein',
        _ => 'Dukaan ko phone number se jodein',
      };

  Future<void> _requestOtp() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final normalized = normalizeIndianMobile(_phoneCtrl.text);
      final deviceId = await ref.read(ledgerRepositoryProvider).getOrCreateDeviceId();
      final res = await ref.read(apiClientProvider).requestOtp(
            phone: normalized,
            deviceId: deviceId,
            deviceLabel: 'Hisabi Mobile',
          );
      _timer?.cancel();
      _resendSec = (res['resendAfterSec'] as int?) ?? 30;
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted || _resendSec <= 0) {
          t.cancel();
          return;
        }
        setState(() => _resendSec -= 1);
      });
      setState(() {
        _challengeId = res['challengeId'] as String?;
        _maskedPhone = res['maskedPhone'] as String?;
        _devOtpPreview = res['devOtpPreview'] as String?;
      });
    } on DomainException catch (e) {
      setState(() => _error = e.message);
    } on ApiException catch (e) {
      setState(() => _error = e.code == 'NETWORK_ERROR'
          ? 'Internet nahi hai. Connect karke dobara koshish karein.'
          : 'OTP bhejne mein dikkat aayi (${e.code}).');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyOtp() async {
    if (_busy || _challengeId == null) return;
    final code = _otpCtrl.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _error = '6-digit OTP daalein.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(ledgerRepositoryProvider);
      final deviceId = await repo.getOrCreateDeviceId();
      final res = await ref.read(apiClientProvider).verifyOtp(
            challengeId: _challengeId!,
            code: code,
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
    } on ApiException catch (e) {
      if (e.code == 'SHOP_ALREADY_BOUND_OTHER') {
        if (mounted) context.go('/recovery/issues?reason=duplicate_account_shop');
        return;
      }
      setState(() => _error = 'Verification fail hui (${e.code}).');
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(HisabiIcons.phone, color: HisabiColors.brand),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Yeh dukaan ke malik ka mobile number hai. Recovery aur cloud backup isi number se chalega.',
                      style: HisabiType.body.copyWith(color: HisabiColors.muted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_challengeId == null) ...[
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Mobile number',
                    prefixText: '+91 ',
                    hintText: '9876543210',
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _busy ? null : _requestOtp,
                    child: Text(_busy ? '...' : 'OTP bhejein'),
                  ),
                ),
              ] else ...[
                Row(
                  children: [
                    Text('OTP bheja gaya: ${_maskedPhone ?? ""}', style: HisabiType.rowName),
                    IconButton(
                      onPressed: () => setState(() {
                        _challengeId = null;
                        _otpCtrl.clear();
                      }),
                      icon: const Icon(HisabiIcons.edit, size: 18),
                      tooltip: 'Number badlein',
                    ),
                  ],
                ),
                if (_devOtpPreview != null) ...[
                  const SizedBox(height: 8),
                  InlineNotice(message: 'DEV OTP: $_devOtpPreview (sirf local testing ke liye)'),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  decoration: const InputDecoration(labelText: '6-digit OTP'),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _busy ? null : _verifyOtp,
                    child: Text(_busy ? '...' : 'Verify karein'),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: (_resendSec > 0 || _busy) ? null : _requestOtp,
                  child: Text(
                    _resendSec > 0 ? 'Dobara bhejein (${_resendSec}s)' : 'OTP dobara bhejein',
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                InlineNotice(message: _error!, isError: true),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
