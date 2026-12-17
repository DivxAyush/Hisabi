import 'errors.dart';

const String kShopTimezone = 'Asia/Kolkata';
const Duration kIstOffset = Duration(hours: 5, minutes: 30);

abstract class ShopClock {
  DateTime nowUtc();
  String todayShopDay() => toShopDay(nowUtc());
}

class SystemShopClock extends ShopClock {
  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}

class FixedShopClock extends ShopClock {
  FixedShopClock(this._utc);
  DateTime _utc;
  void setNow(DateTime utc) => _utc = utc.toUtc();
  @override
  DateTime nowUtc() => _utc.toUtc();
}

final RegExp _dayRe = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

DateTime parseBusinessDayUtcMidnight(String dayStr) {
  final m = _dayRe.firstMatch(dayStr);
  if (m == null) {
    throw const DomainException('VALIDATION_ERROR', 'Business day must be YYYY-MM-DD.');
  }
  final year = int.parse(m.group(1)!);
  final month = int.parse(m.group(2)!);
  final day = int.parse(m.group(3)!);
  if (month < 1 || month > 12 || day < 1 || day > 31) {
    throw const DomainException('VALIDATION_ERROR', 'Invalid calendar date.');
  }
  final dt = DateTime.utc(year, month, day);
  if (dt.year != year || dt.month != month || dt.day != day) {
    throw const DomainException('VALIDATION_ERROR', 'Non-existent calendar date.');
  }
  return dt;
}

String validateBusinessDay(String dayStr, {String? maxShopDayStr}) {
  parseBusinessDayUtcMidnight(dayStr);
  if (maxShopDayStr != null) {
    parseBusinessDayUtcMidnight(maxShopDayStr);
    if (dayStr.compareTo(maxShopDayStr) > 0) {
      throw const DomainException('FUTURE_BUSINESS_DAY', 'Future business day is not allowed.');
    }
  }
  return dayStr;
}

String toShopDay(DateTime utc) {
  final ist = utc.toUtc().add(kIstOffset);
  final y = ist.year.toString().padLeft(4, '0');
  final m = ist.month.toString().padLeft(2, '0');
  final d = ist.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

int daysBetween(String fromDayStr, String toDayStr) {
  final a = parseBusinessDayUtcMidnight(fromDayStr);
  final b = parseBusinessDayUtcMidnight(toDayStr);
  return b.difference(a).inDays;
}

String addCalendarDays(String dayStr, int deltaDays) {
  final dt = parseBusinessDayUtcMidnight(dayStr).add(Duration(days: deltaDays));
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String monthStartForDay(String dayStr) {
  final dt = parseBusinessDayUtcMidnight(dayStr);
  return '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-01';
}

const List<String> _monthsShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatDayShort(String dayStr) {
  final dt = parseBusinessDayUtcMidnight(dayStr);
  return '${dt.day} ${_monthsShort[dt.month - 1]} ${dt.year}';
}

String formatDayCompact(String dayStr) {
  final dt = parseBusinessDayUtcMidnight(dayStr);
  return '${dt.day} ${_monthsShort[dt.month - 1]}';
}

String formatIstTime(DateTime utc) {
  final ist = utc.toUtc().add(kIstOffset);
  final hour12 = ist.hour % 12 == 0 ? 12 : ist.hour % 12;
  final min = ist.minute.toString().padLeft(2, '0');
  final ampm = ist.hour >= 12 ? 'PM' : 'AM';
  return '$hour12:$min $ampm';
}
