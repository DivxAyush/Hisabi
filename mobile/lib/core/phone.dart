import 'errors.dart';

String normalizeSearchText(String input) {
  return input.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
}

String validateSafeText(String raw, int maxLen, String fieldName) {
  final trimmed = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (trimmed.isEmpty || trimmed.runes.length > maxLen) {
    throw DomainException('VALIDATION_ERROR', '$fieldName must be 1..$maxLen characters.');
  }
  if (RegExp(r'[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]').hasMatch(trimmed)) {
    throw DomainException('VALIDATION_ERROR', '$fieldName contains control characters.');
  }
  return trimmed;
}

String validateMultilineNote(String raw, {int maxLen = 240}) {
  final trimmed = raw.trim();
  if (trimmed.runes.length > maxLen) {
    throw DomainException('VALIDATION_ERROR', 'Note cannot exceed $maxLen characters.');
  }
  if (RegExp(r'[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]').hasMatch(trimmed)) {
    throw const DomainException('VALIDATION_ERROR', 'Note contains control characters.');
  }
  return trimmed;
}

String normalizeIndianMobile(String raw) {
  final digits = raw.replaceAll(RegExp(r'[\s\-()]'), '');
  String ten;
  if (digits.startsWith('+91')) {
    ten = digits.substring(3);
  } else if (digits.startsWith('91') && digits.length == 12) {
    ten = digits.substring(2);
  } else if (digits.startsWith('0') && digits.length == 11) {
    ten = digits.substring(1);
  } else {
    ten = digits;
  }
  if (!RegExp(r'^[6-9]\d{9}$').hasMatch(ten)) {
    throw const DomainException('VALIDATION_ERROR', 'Enter a valid 10-digit Indian mobile number.');
  }
  return '+91$ten';
}

String? normalizeOptionalPhone(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  return normalizeIndianMobile(raw);
}

String maskPhone(String? e164) {
  if (e164 == null || e164.length < 4) return '';
  return '+91 ••••••${e164.substring(e164.length - 4)}';
}
