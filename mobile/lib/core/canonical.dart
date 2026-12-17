import 'dart:convert';
import 'package:crypto/crypto.dart';

Object? canonicalizeValue(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value.toUtc().toIso8601String();
  if (value is List) {
    return value.map(canonicalizeValue).toList(growable: false);
  }
  if (value is Map) {
    final keys = value.keys.map((k) => k.toString()).toList()..sort();
    final out = <String, Object?>{};
    for (final k in keys) {
      final v = canonicalizeValue(value[k]);
      if (v != null) {
        out[k] = v;
      }
    }
    return out;
  }
  return value;
}

String canonicalJson(Object? value) => jsonEncode(canonicalizeValue(value));

String sha256Canonical(Object? value) {
  final bytes = utf8.encode(canonicalJson(value));
  return sha256.convert(bytes).toString();
}

String computeOperationHash({
  required String shopId,
  required String opId,
  required int writerGeneration,
  required int localSeq,
  required String type,
  int schemaVersion = 1,
  int baseCustomerVersion = 0,
  required DateTime recordedAtUtc,
  required Map<String, Object?> body,
}) {
  return sha256Canonical({
    'baseCustomerVersion': baseCustomerVersion,
    'body': body,
    'localSeq': localSeq,
    'opId': opId,
    'recordedAt': recordedAtUtc.toUtc().toIso8601String(),
    'schemaVersion': schemaVersion,
    'shopId': shopId,
    'type': type,
    'writerGeneration': writerGeneration,
  });
}

String makePostingSlot(int writerGeneration, int localSeq, int ordinal, String entryId) {
  final gen = writerGeneration.toString().padLeft(6, '0');
  final seq = localSeq.toString().padLeft(10, '0');
  final ord = ordinal.toString().padLeft(4, '0');
  return '$gen:$seq:$ord:$entryId';
}
