import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/errors.dart';
import '../../core/money.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';

class RestoreScreen extends ConsumerStatefulWidget {
  const RestoreScreen({
    super.key,
    this.shopId,
    this.ownerId,
    this.source = 'all',
  });

  final String? shopId;
  final String? ownerId;
  final String source;

  @override
  ConsumerState<RestoreScreen> createState() => _RestoreScreenState();
}

class _RestoreScreenState extends ConsumerState<RestoreScreen> {
  final _passCtrl = TextEditingController();
  bool _busy = false;
  String? _status;
  String? _error;

  @override
  void dispose() {
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _exportPortable() async {
    final shop = ref.read(activeShopProvider).value;
    if (shop == null || _busy) return;
    if (_passCtrl.text.trim().length < 6) {
      setState(() => _error = 'Kam se kam 6 characters ka recovery password daalein.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _status = null;
    });
    try {
      final bytes = await ref.read(portableBackupServiceProvider).exportEncryptedPortableBackup(
            shopId: shop.shopId,
            recoveryPassphrase: _passCtrl.text.trim(),
          );
      final outUri = await FilePicker.saveFile(
        dialogTitle: 'Save .hisabi backup',
        fileName: 'Hisabi_${shop.shopId}.hisabi',
        bytes: bytes,
      );
      setState(() => _status = outUri != null ? 'Encrypted .hisabi copy saved.' : 'Save cancelled.');
    } on DomainException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restorePortable() async {
    if (_busy) return;
    if (_passCtrl.text.trim().length < 6) {
      setState(() => _error = 'Backup kholne ke liye recovery password daalein.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _status = null;
    });
    try {
      final picked = await FilePicker.pickFiles();
      if (picked.isEmpty) {
        setState(() => _busy = false);
        return;
      }
      final f = picked.first;
      if (f.path == null) {
        setState(() => _busy = false);
        return;
      }
      final bytes = await File(f.path!).readAsBytes();
      final res = await ref.read(portableBackupServiceProvider).verifyAndRestorePortableBackup(
            fileBytes: bytes,
            recoveryPassphrase: _passCtrl.text.trim(),
          );
      ref.read(dataRevisionProvider.notifier).bump();
      setState(() {
        _status = 'Restored ${res.shopName} (${res.customers} customers, ${formatPaiseInr(res.outstandingPaise)}).';
      });
      if (mounted) context.go('/home');
    } on DomainException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Backup file corrupt ya galat password hai.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreFromCloud() async {
    if (_busy || widget.shopId == null || widget.ownerId == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(ledgerRepositoryProvider);
      final deviceId = await repo.getOrCreateDeviceId();
      final res = await ref.read(syncEngineProvider).restoreFromCloud(
            shopId: widget.shopId!,
            ownerId: widget.ownerId!,
            newDeviceId: deviceId,
          );
      ref.read(dataRevisionProvider.notifier).bump();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Restore complete · Rev ${res.revision} · ${res.customers} customers · ${formatPaiseInr(res.outstandingPaise)}',
            ),
          ),
        );
        context.go('/home');
      }
    } on DomainException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'Cloud restore fail hua ($e). Purana phone data surakshit hai.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeShop = ref.watch(activeShopProvider).value;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(HisabiIcons.back)),
        title: const Text('Backup & Restore'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.shopId != null && widget.ownerId != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Cloud Restore (Verified Account)', style: HisabiType.sectionTitle),
                      const SizedBox(height: 6),
                      Text('Shop ID: ${widget.shopId}', style: HisabiType.label),
                      const SizedBox(height: 8),
                      const InlineNotice(
                        message: 'Purane phone ki unsynced entries shayad server par na pahunchi hon.',
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _busy ? null : _restoreFromCloud,
                          child: Text(_busy ? 'Restoring...' : 'Verify & Restore Cloud Ledger'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Protected Portable Copy (.hisabi)', style: HisabiType.sectionTitle),
                    const SizedBox(height: 6),
                    const Text(
                      'Password bhoolne par file khul nahi sakegi. PIN, OTP ya login token is file mein save nahi hote.',
                      style: HisabiType.label,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Recovery password (min 6 chars)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (activeShop != null) ...[
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _busy ? null : _exportPortable,
                          icon: const Icon(HisabiIcons.shieldCheck),
                          label: const Text('Save protected .hisabi copy'),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _restorePortable,
                        icon: const Icon(HisabiIcons.history),
                        label: const Text('Restore from .hisabi file'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              InlineNotice(message: _error!, isError: true),
            ],
            if (_status != null) ...[
              const SizedBox(height: 12),
              InlineNotice(message: _status!),
            ],
          ],
        ),
      ),
    );
  }
}
