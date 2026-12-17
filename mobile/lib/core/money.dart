import 'errors.dart';

const int kMaxEntryPaise = 90000000000000; // ₹90,000 crore
const int kMaxTotalPaise = 900000000000000000; // Safe within signed 64-bit int

final RegExp _westernGroupRe = RegExp(r'^\d{1,3}(,\d{3})+$');
final RegExp _indianGroupRe = RegExp(r'^\d{1,2}(,\d{2})*,\d{3}$');
final RegExp _plainIntRe = RegExp(r'^\d+$');
final RegExp _fracRe = RegExp(r'^\d{1,2}$');

String normalizeDevanagariDigits(String input) {
  final sb = StringBuffer();
  for (final unit in input.codeUnits) {
    if (unit >= 0x0966 && unit <= 0x096F) {
      sb.writeCharCode(0x30 + (unit - 0x0966));
    } else {
      sb.writeCharCode(unit);
    }
  }
  return sb.toString();
}

/// Strictly parses a human-entered rupee string into positive integer paise.
/// Never uses IEEE-754 floating-point multiplication.
int parseRupeesStrict(String raw) {
  final normalized = normalizeDevanagariDigits(raw.trim());
  if (normalized.isEmpty) {
    throw const DomainException('INVALID_AMOUNT', 'Amount cannot be empty.');
  }
  if (normalized.startsWith('+') ||
      normalized.startsWith('-') ||
      RegExp(r'[eE\s]').hasMatch(normalized)) {
    throw const DomainException('INVALID_AMOUNT', 'Invalid characters or exponent notation.');
  }

  final parts = normalized.split('.');
  if (parts.length > 2) {
    throw const DomainException('INVALID_AMOUNT', 'Multiple decimal points.');
  }

  final intRaw = parts[0];
  final fracRaw = parts.length == 2 ? parts[1] : '';

  if (parts.length == 2 && fracRaw.isEmpty) {
    throw const DomainException('INVALID_AMOUNT', 'Trailing decimal point requires digits.');
  }
  if (intRaw.isEmpty) {
    throw const DomainException('INVALID_AMOUNT', 'Missing integer part before decimal.');
  }
  if (parts.length == 2 && !_fracRe.hasMatch(fracRaw)) {
    throw const DomainException('INVALID_AMOUNT', 'Maximum two decimal places allowed.');
  }

  String intClean;
  if (intRaw.contains(',')) {
    if (!_westernGroupRe.hasMatch(intRaw) && !_indianGroupRe.hasMatch(intRaw)) {
      throw const DomainException('INVALID_AMOUNT', 'Malformed digit grouping.');
    }
    intClean = intRaw.replaceAll(',', '');
  } else {
    if (!_plainIntRe.hasMatch(intRaw)) {
      throw const DomainException('INVALID_AMOUNT', 'Invalid digits in amount.');
    }
    intClean = intRaw;
  }

  final fracPadded = fracRaw.padRight(2, '0');
  final big = BigInt.tryParse('$intClean$fracPadded');
  if (big == null || big <= BigInt.zero || big > BigInt.from(kMaxEntryPaise)) {
    throw const DomainException('INVALID_AMOUNT', 'Amount out of valid positive range.');
  }
  return big.toInt();
}

int parsePaiseWire(Object? raw, {bool allowZero = false}) {
  BigInt? big;
  if (raw is int) {
    big = BigInt.from(raw);
  } else if (raw is String) {
    if (!RegExp(r'^\d+$').hasMatch(raw)) {
      throw const DomainException('INVALID_AMOUNT', 'Wire paise must be digits.');
    }
    if (raw.length > 1 && raw.startsWith('0')) {
      throw const DomainException('INVALID_AMOUNT', 'Wire paise cannot have leading zeros.');
    }
    big = BigInt.tryParse(raw);
  }
  if (big == null) {
    throw const DomainException('INVALID_AMOUNT', 'Invalid paise representation.');
  }
  if (allowZero ? big < BigInt.zero : big <= BigInt.zero) {
    throw const DomainException('INVALID_AMOUNT', 'Paise must be positive.');
  }
  if (big > BigInt.from(kMaxTotalPaise)) {
    throw const DomainException('INVALID_AMOUNT', 'Paise overflow.');
  }
  return big.toInt();
}

int addCheckedPaise(int a, int b) {
  final sum = BigInt.from(a) + BigInt.from(b);
  final max = BigInt.from(kMaxTotalPaise);
  if (sum > max || sum < -max) {
    throw const DomainException('INVALID_AMOUNT', 'Checked paise accumulator overflow.');
  }
  return sum.toInt();
}

String formatIndianDigits(String intDigits) {
  if (intDigits.length <= 3) return intDigits;
  final lastThree = intDigits.substring(intDigits.length - 3);
  var rest = intDigits.substring(0, intDigits.length - 3);
  final groups = <String>[];
  while (rest.length > 2) {
    groups.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) {
    groups.insert(0, rest);
  }
  return '${groups.join(',')},$lastThree';
}

String formatPaiseInr(int paise, {bool withSymbol = true}) {
  final neg = paise < 0;
  final abs = paise.abs();
  final rupees = abs ~/ 100;
  final rem = abs % 100;
  final grouped = formatIndianDigits(rupees.toString());
  final frac = rem == 0 ? '' : '.${rem.toString().padLeft(2, '0')}';
  final prefix = '${neg ? '-' : ''}${withSymbol ? '₹' : ''}';
  return '$prefix$grouped$frac';
}
