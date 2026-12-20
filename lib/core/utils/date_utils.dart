import 'pahlavi_calendar.dart';
import '../constants/strings.dart';

class DateHelper {
  static String _pad(int n) => n.toString().padLeft(2, '0');

  static String today() => formatDateISO(DateTime.now());

  static String nowTime() {
    final now = DateTime.now();
    return '${_pad(now.hour)}:${_pad(now.minute)}';
  }

  static String formatDateISO(DateTime d) =>
      '${d.year}-${_pad(d.month)}-${_pad(d.day)}';

  static DateTime parseDate(String s) {
    final parts = s.split('-');
    final y = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 0 : 0;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1;
    final d = parts.length > 2 ? int.tryParse(parts[2]) ?? 1 : 1;
    return DateTime(y, m, d);
  }

  static bool isValidIsoDate(String s) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)) return false;
    final parts = s.split('-').map(int.parse).toList();
    final y = parts[0], m = parts[1], d = parts[2];
    if (m < 1 || m > 12 || d < 1 || d > 31) return false;
    final dt = DateTime(y, m - 1 + 1, d);
    return dt.year == y && dt.month == m && dt.day == d;
  }

  static String addDays(String dateStr, int n) {
    final d = parseDate(dateStr);
    return formatDateISO(DateTime(d.year, d.month, d.day + n));
  }

  static String yesterday() {
    final d = DateTime.now();
    return formatDateISO(DateTime(d.year, d.month, d.day - 1));
  }

  static String lastYearDate() {
    final d = DateTime.now();
    final month = d.month;
    int day = d.day;
    if (month == 2 && day == 29) day = 28;
    return formatDateISO(DateTime(d.year - 1, month, day));
  }

  static String friendlyDate(String dateStr, {bool usePahlavi = false, String lang = 'en'}) {
    if (dateStr.isEmpty) return '';
    if (dateStr == today()) return Strings.t('today', lang);
    if (dateStr == yesterday()) return Strings.t('yesterday', lang);
    if (usePahlavi) return PahlaviCalendar.isoToPahlaviString(dateStr, lang: lang);
    final parts = dateStr.split('-');
    if (parts.length != 3) return dateStr;
    final m = int.tryParse(parts[1]) ?? 0;
    final d = int.tryParse(parts[2]) ?? 0;
    final y = parts[0];
    if (m < 1 || m > 12) return dateStr;
    return '${shortMonth(m)} ${d.toString().padLeft(2, '0')}, $y';
  }

  static String monthName(int m, {String lang = 'en'}) {
    const months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return (m >= 1 && m <= 12) ? months[m] : '';
  }

  static String shortMonth(int m) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return (m >= 1 && m <= 12) ? months[m] : '';
  }

  static int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

  static int dayOfWeekIso(int year, int month, int day) =>
      DateTime(year, month, day).weekday - 1;

  /// Computes active consecutive writing streak (in days).
  /// If today has an entry, counts backwards from today; otherwise checks from
  /// yesterday so an ongoing streak is preserved until the end of today.
  static int calculateStreak(List<String> normalDates) {
    if (normalDates.isEmpty) return 0;
    final dateSet = normalDates.toSet();
    DateTime check = DateTime.now();
    check = DateTime(check.year, check.month, check.day);
    if (!dateSet.contains(formatDateISO(check))) {
      check = DateTime(check.year, check.month, check.day - 1);
      if (!dateSet.contains(formatDateISO(check))) return 0;
    }
    int streak = 0;
    while (streak <= 3650) {
      final iso = formatDateISO(check);
      if (dateSet.contains(iso)) {
        streak++;
        check = DateTime(check.year, check.month, check.day - 1);
      } else {
        break;
      }
    }
    return streak;
  }

  static List<String> getGapDates(List<String> normalDates, {int maxGaps = 90}) {
    if (normalDates.isEmpty) return [];
    final dateSet = normalDates.toSet();
    final sorted = dateSet.toList()..sort();
    final earliest = parseDate(sorted.first);
    final yest = parseDate(yesterday());
    final gaps = <String>[];
    var cur = earliest;
    while (!cur.isAfter(yest)) {
      final ds = formatDateISO(cur);
      if (!dateSet.contains(ds)) {
        gaps.add(ds);
        if (gaps.length >= maxGaps) break;
      }
      cur = DateTime(cur.year, cur.month, cur.day + 1);
    }
    return gaps;
  }

  static String daysAgo(int days) {
    final d = DateTime.now();
    return formatDateISO(DateTime(d.year, d.month, d.day - days));
  }
}
